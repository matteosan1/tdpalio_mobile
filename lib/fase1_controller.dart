import 'dart:math';
import 'package:flutter/foundation.dart';
import 'models.dart';
import 'game_state.dart';

class Fase1Controller {
  final GiocoState state;
  final Function() onStateChanged;

  List<Contrada> contradeDiDiritto = [];
  List<Contrada> contradeDaEstrarre = [];
  List<Contrada> contradeEstratte = [];
  
  bool inCorso = false;
  bool completata = false;

  Fase1Controller({
    required this.state,
    required this.onStateChanged,
  }) {
    _inizializza();
  }

  void _inizializza() {
    // 7 di diritto e 10 da estrarre
    contradeDiDiritto = state.tutteLeContrade.take(7).toList();
    final idsDiDiritto = contradeDiDiritto.map((c) => c.id).toSet();
    
    contradeDaEstrarre = state.tutteLeContrade
        .where((c) => !idsDiDiritto.contains(c.id))
        .toList();

    // Impostiamo già le 7 di diritto dentro lo stato globale
    state.contradeInPiazza = List.from(contradeDiDiritto);
  }

  Future<void> avviaEstrazione() async {
    if (inCorso || completata) return;

    inCorso = true;
    onStateChanged(); // Notifica l'UI tramite il padre

    final random = Random();
    final urna = List<Contrada>.from(contradeDaEstrarre);

    for (int i = 0; i < 3; i++) {
      await Future.delayed(const Duration(milliseconds: 1200));

      final estratta = urna.removeAt(random.nextInt(urna.length));
      contradeEstratte.add(estratta);
      
      state.contradeInPiazza.add(estratta);

      onStateChanged();
    }

    inCorso = false;
    completata = true;
    onStateChanged();
  }
}