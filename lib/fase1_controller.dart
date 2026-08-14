import 'dart:math';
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
    contradeDiDiritto = state.tutteLeContrade.take(7).toList();
    final idsDiDiritto = contradeDiDiritto.map((c) => c.id).toSet();
    
    contradeDaEstrarre = state.tutteLeContrade
        .where((c) => !idsDiDiritto.contains(c.id))
        .toList();

    state.contradeInPiazza = List.from(contradeDiDiritto);
  }

  Future<void> avviaEstrazione() async {
    if (inCorso || completata) return;

    inCorso = true;
    onStateChanged();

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