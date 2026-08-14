import 'dart:math';
import 'models.dart';

abstract class AstaEvaluator {
  static double indiceTargetFantino({
    required Fantino fantino,
    required Accoppiata accoppiata,
    required int budgetMedio,
    Cavallo? cavalloAvversaria,
  }) {
    final int vBase = valoreMercatoBase(
      fantino: fantino,
      cavallo: accoppiata.cavallo,
      budgetMedio: budgetMedio,
    );

    final double percBudget = fracBudgetPerFantino(
      contrada: accoppiata.contrada,
      cavallo: accoppiata.cavallo,
      cavalloAvversaria: cavalloAvversaria,
    );

    final double budget = accoppiata.contrada.denaro * percBudget;
    final double a = fantino.rapporti[accoppiata.contrada.id] / 10.0;
    
    final double fattoreFattibilita = (vBase <= budget) 
        ? 1.0 
        : max(0.2, 1.0 - (vBase - budget) / budget);

    return (fantino.B() * 0.5 + a * 0.3) * fattoreFattibilita;
  }

  static List<Fantino> selezionaTargetFantini({
    required Accoppiata accoppiata,
    required List<Fantino> fantiniDisponibili,
    required int budgetMedio,
    Cavallo? cavalloAvversaria,
    int maxTarget = 3,
  }) {
    final listaOrdinata = List<Fantino>.from(fantiniDisponibili)
      ..sort((a, b) => indiceTargetFantino(
            fantino: b,
            accoppiata: accoppiata,
            budgetMedio: budgetMedio,
            cavalloAvversaria: cavalloAvversaria,
          ).compareTo(indiceTargetFantino(
            fantino: a,
            accoppiata: accoppiata,
            budgetMedio: budgetMedio,
            cavalloAvversaria: cavalloAvversaria,
          )));

    return listaOrdinata.take(maxTarget).toList();
  }

  static int valoreMercatoBase({
    required Fantino fantino,
    required Cavallo cavallo,
    required int budgetMedio,
  }) {
    final double m = 1.5 - cavallo.B();
    return (budgetMedio * pow(fantino.B(), 2) * m).round();
  }

  static double utilitaFantino({
    required Fantino fantino,
    required Cavallo cavallo,
    required Contrada contrada,
    required double offertaEconomica,
    required double richiestaBase,
  }) {
    final double bravura = fantino.B();
    final double wCavallo = bravura;
    final double wSoldi = 1.0 - wCavallo;

    final double offertaNorm = ((offertaEconomica / richiestaBase) * 50).clamp(0.0, 100.0);
    final double affinita = 0.8 + fantino.rapporti[contrada.id] * 0.4;

    return (offertaNorm * wSoldi + cavallo.B() * wCavallo) * affinita;
  }

  static double fracBudgetPerFantino({
    required Contrada contrada,
    required Cavallo cavallo,
    Cavallo? cavalloAvversaria,
  }) {
    const double basePercent = 0.40;
    final double deltaCavallo = (cavallo.B() - 50) * 0.05;
    final double deltaDigiuno = (contrada.vittorie.cuffia * 0.01).clamp(0.0, 0.25);

    double deltaAvversaria = 0.0;
    if (cavalloAvversaria != null) {
      final double diff = cavalloAvversaria.B() - cavallo.B();
      if (diff > 0) {
        deltaAvversaria = diff * 0.04;
      }
    }

    return (basePercent + deltaCavallo + deltaDigiuno - deltaAvversaria).clamp(0.15, 0.80);
  }
}

class OffertaAsta {
  final Accoppiata accoppiata;
  final double importo;
  final double utilitaPerFantino;

  OffertaAsta({
    required this.accoppiata,
    required this.importo,
    required this.utilitaPerFantino,
  });
}

class GestoreAstaFantino {
  final Fantino fantino;
  final int budgetMedioGioco;
  final List<Accoppiata> partecipanti;

  GestoreAstaFantino({
    required this.fantino,
    required this.budgetMedioGioco,
    required this.partecipanti,
  });

  OffertaAsta? eseguiAsta() {
    final Random random = Random();
    OffertaAsta? miglioreOfferta;
    
    // Mappa per tracciare il budget massimo e lo stato attivo direttamente sull'accoppiata
    final Map<int, double> budgetMaxMap = {
      for (var p in partecipanti)
        p.contrada.id: p.contrada.denaro * AstaEvaluator.fracBudgetPerFantino(
          contrada: p.contrada, 
          cavallo: p.cavallo,
        )
    };

    final Set<int> contradeRitirate = {};

    print("==================================================");
    print("INIZIO ASTA PER: ${fantino.nome} '${fantino.soprannome}'");
    print("==================================================");

    // FASE 1: Offerte iniziali
    for (var p in partecipanti) {
      final double budgetMax = budgetMaxMap[p.contrada.id]!;
      final int vBase = AstaEvaluator.valoreMercatoBase(
        fantino: fantino,
        cavallo: p.cavallo,
        budgetMedio: budgetMedioGioco,
      );

      final double offertaIniziale = min(budgetMax, vBase * 0.70);
      final double utilita = AstaEvaluator.utilitaFantino(
        fantino: fantino,
        cavallo: p.cavallo,
        contrada: p.contrada,
        offertaEconomica: offertaIniziale,
        richiestaBase: vBase.toDouble(),
      );

      print("${p.contrada.nome} (Budget Max: ${budgetMax.toStringAsFixed(0)}) "
            "offre: ${offertaIniziale.toStringAsFixed(0)} € [U = ${utilita.toStringAsFixed(1)}]");

      if (miglioreOfferta == null || utilita > miglioreOfferta.utilitaPerFantino) {
        miglioreOfferta = OffertaAsta(
          accoppiata: p,
          importo: offertaIniziale,
          utilitaPerFantino: utilita,
        );
      }
    }

    // FASE 2: Rilanci
    bool ciSonoStatiRilanci = true;
    int turno = 1;

    while (ciSonoStatiRilanci) {
      ciSonoStatiRilanci = false;
      print("\n--- TURNO D'ASTA #$turno ---");
      print("In testa: ${miglioreOfferta!.accoppiata.contrada.nome} con "
            "${miglioreOfferta.importo.toStringAsFixed(0)} € "
            "(Gradimento: ${miglioreOfferta.utilitaPerFantino.toStringAsFixed(1)})");

      for (var p in partecipanti) {
        if (contradeRitirate.contains(p.contrada.id) || p.contrada.id == miglioreOfferta!.accoppiata.contrada.id) {
          continue;
        }

        final double budgetMax = budgetMaxMap[p.contrada.id]!;
        final int vBase = AstaEvaluator.valoreMercatoBase(
          fantino: fantino,
          cavallo: p.cavallo,
          budgetMedio: budgetMedioGioco,
        );

        final double incremento = 0.10 + (random.nextDouble() * 0.05);
        double nuovaOfferta = min(budgetMax, miglioreOfferta.importo * (1.0 + incremento));

        final double nuovaUtilita = AstaEvaluator.utilitaFantino(
          fantino: fantino,
          cavallo: p.cavallo,
          contrada: p.contrada,
          offertaEconomica: nuovaOfferta,
          richiestaBase: vBase.toDouble(),
        );

        if (nuovaOfferta <= budgetMax && nuovaUtilita > miglioreOfferta.utilitaPerFantino) {
          print("${p.contrada.nome} RILANCIA a ${nuovaOfferta.toStringAsFixed(0)} € [Nuova U = ${nuovaUtilita.toStringAsFixed(1)}]");
          
          miglioreOfferta = OffertaAsta(
            accoppiata: p,
            importo: nuovaOfferta,
            utilitaPerFantino: nuovaUtilita,
          );
          ciSonoStatiRilanci = true;
        } else {
          print("${p.contrada.nome} si ritira dall'asta.");
          contradeRitirate.add(p.contrada.id);
        }
      }
      turno++;
    }

    print("\n==================================================");
    print("ASTA CONCLUSA!");
    print("${fantino.soprannome} MONTA IN ${miglioreOfferta?.accoppiata.contrada.nome.toUpperCase()} "
          "per ${miglioreOfferta?.importo.toStringAsFixed(0)} €\n");

    return miglioreOfferta;
  }
}

class MercatoFantiniEngine {
  final List<Accoppiata> contradeInPiazza;
  final List<Fantino> fantiniDisponibili;
  final int budgetMedioGioco;

  MercatoFantiniEngine({
    required this.contradeInPiazza,
    required this.fantiniDisponibili,
    required this.budgetMedioGioco,
  });

  Map<int, Fantino> eseguiSessioneMercato() {
    final Map<int, List<Fantino>> mappaTargetContrade = {};

    print("=== FASE 1: SELEZIONE STRATEGICA DEI TARGET ===");
    for (var acc in contradeInPiazza) {
      final topTarget = AstaEvaluator.selezionaTargetFantini(
        accoppiata: acc,
        fantiniDisponibili: fantiniDisponibili,
        budgetMedio: budgetMedioGioco,
      );
      mappaTargetContrade[acc.contrada.id] = topTarget;

      print("${acc.contrada.nome} (Cavallo: ${acc.cavallo.nome}) punta su: "
            "${topTarget.map((f) => f.soprannome).join(', ')}");
    }

    print("\n=== FASE 2: AVVIO DELLE TRATTATIVE E ASTE ===");
    final Map<int, Fantino> ingaggiFinali = {};
    final List<Fantino> fantiniOrdinati = List.from(fantiniDisponibili)
      ..sort((a, b) => b.B().compareTo(a.B()));

    for (var fantino in fantiniOrdinati) {
      // Filtra direttamente le accoppiate interessate
      final partecipantiPerQuestoFantino = contradeInPiazza.where((acc) {
        if (ingaggiFinali.containsKey(acc.contrada.id)) return false;
        final target = mappaTargetContrade[acc.contrada.id] ?? [];
        return target.any((f) => f.id == fantino.id);
      }).toList();

      if (partecipantiPerQuestoFantino.isNotEmpty) {
        final gestoreAsta = GestoreAstaFantino(
          fantino: fantino,
          budgetMedioGioco: budgetMedioGioco,
          partecipanti: partecipantiPerQuestoFantino,
        );

        final esitoAsta = gestoreAsta.eseguiAsta();

        if (esitoAsta != null) {
          ingaggiFinali[esitoAsta.accoppiata.contrada.id] = fantino;
        }
      }
    }

    return ingaggiFinali;
  }
}