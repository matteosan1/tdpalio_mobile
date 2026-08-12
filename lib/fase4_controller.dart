import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'models.dart';
import 'fase4_models.dart';

enum StatoMossa {
  allineamento, // I cavalli entrano ai canapi
  pronti,       // Rincorsa pronta ad entrare
  partiti,      // Corsa in svolgimento
  finita,       // Un cavallo ha tagliato il traguardo
}

class Fase4Controller extends ChangeNotifier {
  final List<Contrada> contradeInPiazza;
  final Map<String, Cavallo> cavalli;
  final Map<String, Fantino> fantini;

  StatoMossa statoMossa = StatoMossa.allineamento;
  List<PosizioneCorsa> classificaInCorsa = [];
  PosizioneCorsa? vincitore;
  
  Timer? _ticker;
  final Random _random = Random();
  final double _lunghezzaTotalePista = 990.0; // 3 giri x 330 metri

  Fase4Controller({
    required this.contradeInPiazza,
    required this.cavalli,
    required this.fantini,
  }) {
    _preparaMossa();
  }

  /// 1. Estrazione dei posti ai canapi e preparazione della Mossa
  void _preparaMossa() {
    final estrazione = List<Contrada>.from(contradeInPiazza)..shuffle(_random);

    classificaInCorsa = List.generate(estrazione.length, (index) {
      final c = estrazione[index];
      final cav = cavalli[c.id]!;
      final fan = fantini[c.id]!;

      return PosizioneCorsa(
        contradaId: c.id,
        nomeContrada: c.nomeCompleto,
        nomeCavallo: cav.nome,
        nomeFantino: fan.nomeCompletoFormatted,
        postoAiCanapi: index + 1,
      );
    });

    statoMossa = StatoMossa.pronti;
    notifyListeners();
  }

  /// 2. Abbatte il canape e avvia il timer della simulazione
  void sganciaCanape() {
    if (statoMossa != StatoMossa.pronti) return;

    statoMossa = StatoMossa.partiti;
    notifyListeners();

    _ticker = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      _aggiornaAvanzamentoCorsa();
    });
  }

  /// 3. Motore Fisico/Randomico di avanzamento ad ogni tick
  void _aggiornaAvanzamentoCorsa() {
    if (statoMossa != StatoMossa.partiti) return;

    bool qualcunoHaVinto = false;

    for (var pos in classificaInCorsa) {
      if (pos.isCaduto) continue;

      final cav = cavalli[pos.contradaId]!;
      final fan = fantini[pos.contradaId]!;

      // Calcolo della velocità base (m/s simulati)
      double spinta = cav.velocita * 1.2;
      double guida = pos.isScosso ? (cav.velocita * 0.9) : (fan.abilitaGuida * 1.1);
      
      // Bonus partenza per chi era in prima fila
      if (pos.metriPercorsi < 50) {
        spinta += (10 - pos.postoAiCanapi) * 0.4;
      }

      // Evento Rischio Caduta nelle curve (San Martino / Casato ogni ~165 metri)
      final puntoCurva = (pos.metriPercorsi % 165);
      if (puntoCurva < 8 && pos.metriPercorsi > 50 && !pos.isScosso) {
        if (_random.nextDouble() < 0.02) { // 2% di possibilità di scavallo alle curve
          pos.isScosso = true;
        }
      }

      // Variazione casuale della corsa (traiettoria, stanchezza, ostacoli)
      double variazione = (_random.nextDouble() * 3.0) - 1.0;

      // Avanzamento metri
      pos.metriPercorsi += (spinta + guida + variazione).clamp(2.0, 15.0);

      // Verifico se ha raggiunto/superato il traguardo del 3° giro
      if (pos.metriPercorsi >= _lunghezzaTotalePista) {
        qualcunoHaVinto = true;
      }
    }

    // Ordino la classifica visiva in base ai metri percorsi
    classificaInCorsa.sort((a, b) => b.metriPercorsi.compareTo(a.metriPercorsi));

    // Se un cavallo ha tagliato il traguardo per primo
    if (qualcunoHaVinto) {
      _ticker?.cancel();
      vincitore = classificaInCorsa.first;
      statoMossa = StatoMossa.finita;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}