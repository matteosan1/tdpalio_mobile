import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'models.dart';

enum SottoFaseTratta {
  selezioneLotto, // Selezione dei 10 cavalli
  estrazione,      // Assegnazione casuale a sorte
  completata,      // Fine della Tratta
}

class Fase2Controller extends ChangeNotifier {
  final List<Contrada> contradeInPiazza; // Le 10 della Fase 1
  final List<Cavallo> rosaCavalliTotali;  // Rosa di cavalli tra cui scegliere

  final List<Cavallo> lottoSelezionato = [];
  final Map<String, Cavallo> assegnazioni = {}; // contradaId -> Cavallo

  SottoFaseTratta sottoFase = SottoFaseTratta.selezioneLotto;
  bool estrazioneInCorso = false;

  // Traccia l'ultima associazione per animazione visiva
  String? ultimaContradaEstrattaId;
  Cavallo? ultimoCavalloEstratto;

  Fase2Controller({
    required this.contradeInPiazza,
    required this.rosaCavalliTotali,
  }) {
    // Se la rosa è esattamente di 10 cavalli, li seleziona in automatico
    if (rosaCavalliTotali.length == 10) {
      lottoSelezionato.addAll(rosaCavalliTotali);
      sottoFase = SottoFaseTratta.estrazione;
    }
  }

  /// Aggiunge o rimuove un cavallo dal lotto dei 10
  void toggleSelezioneCavallo(Cavallo cavallo) {
    if (sottoFase != SottoFaseTratta.selezioneLotto) return;

    if (lottoSelezionato.contains(cavallo)) {
      lottoSelezionato.remove(cavallo);
    } else if (lottoSelezionato.length < 10) {
      lottoSelezionato.add(cavallo);
    }
    notifyListeners();
  }

  /// Seleziona 10 cavalli in modo automatico (es. scelta casuale o dei migliori)
  void autocompilaLotto() {
    final random = Random();
    final copia = List<Cavallo>.from(rosaCavalliTotali)..shuffle(random);
    lottoSelezionato.clear();
    lottoSelezionato.addAll(copia.take(10));
    sottoFase = SottoFaseTratta.estrazione;
    notifyListeners();
  }

  /// Conferma la selezione dei 10 e passa all'estrazione
  void confermaLotto() {
    if (lottoSelezionato.length == 10) {
      sottoFase = SottoFaseTratta.estrazione;
      notifyListeners();
    }
  }

  /// Esegue la cerimonia d'assegnazione a sorte (un abbinamento ogni 1.5 secondi)
  Future<void> avviaAssegnazioneASorte() async {
    if (estrazioneInCorso || sottoFase != SottoFaseTratta.estrazione) return;

    estrazioneInCorso = true;
    notifyListeners();

    final random = Random();
    final contradeRimanenti = List<Contrada>.from(contradeInPiazza)..shuffle(random);
    final cavalliRimanenti = List<Cavallo>.from(lottoSelezionato)..shuffle(random);

    for (int i = 0; i < 10; i++) {
      await Future.delayed(const Duration(milliseconds: 1400));

      final contrada = contradeRimanenti.removeAt(0);
      final cavallo = cavalliRimanenti.removeAt(0);

      assegnazioni[contrada.id] = cavallo;
      ultimaContradaEstrattaId = contrada.id;
      ultimoCavalloEstratto = cavallo;

      notifyListeners();
    }

    estrazioneInCorso = false;
    sottoFase = SottoFaseTratta.completata;
    notifyListeners();
  }
}