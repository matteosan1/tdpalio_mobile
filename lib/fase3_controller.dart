import 'dart:math';
import 'package:flutter/foundation.dart';
import 'models.dart';

class Fase3Controller extends ChangeNotifier {
  final List<Contrada> contradeInPiazza;
  final Map<String, Cavallo> assegnazioniCavalli; // Dalla Fase 2
  final List<Giocatore> giocatoriUmani;
  final List<Fantino> fantiniTotali;

  final Map<String, Fantino> ingaggi = {}; // contradaId -> Fantino
  List<Fantino> fantiniDisponibili = [];

  Fase3Controller({
    required this.contradeInPiazza,
    required this.assegnazioniCavalli,
    required this.giocatoriUmani,
    required this.fantiniTotali,
  }) {
    fantiniDisponibili = List<Fantino>.from(fantiniTotali);
  }

  /// Verifica se tutte le 10 Contrade hanno ingaggiato un fantino
  bool get completata => ingaggi.length == contradeInPiazza.length;

  /// Restituisce la lista delle contrade controllate da umani che non hanno ancora scelto
  List<Contrada> get contradeUmaneDaScegliere => contradeInPiazza
      .where((c) =>
          isContradaUmana(c.id) && !ingaggi.containsKey(c.id))
      .toList();

  bool isContradaUmana(String contradaId) {
    return giocatoriUmani.any((g) => g.contradaId == contradaId);
  }

  /// Ingaggio da parte di un giocatore umano
  void ingaggiaFantinoUmano({
    required String contradaId,
    required Fantino fantino,
  }) {
    if (!fantiniDisponibili.contains(fantino)) return;

    ingaggi[contradaId] = fantino;
    fantiniDisponibili.remove(fantino);
    notifyListeners();
  }

  /// Completa automaticamente la scelta per tutte le contrade CPU
  void eseguiScelteCPU() {
    final contradeCPU = contradeInPiazza
        .where((c) => !isContradaUmana(c.id) && !ingaggi.containsKey(c.id))
        .toList();

    // Ordiniamo le contrade CPU: chi ha un cavallo più forte ("bombolone") sceglie per prima
    contradeCPU.sort((a, b) {
      final cavalloA = assegnazioniCavalli[a.id];
      final cavalloB = assegnazioniCavalli[b.id];
      final scoreA = (cavalloA?.velocita ?? 0) + (cavalloA?.isBombolone == true ? 5 : 0);
      final scoreB = (cavalloB?.velocita ?? 0) + (cavalloB?.isBombolone == true ? 5 : 0);
      return scoreB.compareTo(scoreA);
    });

    final random = Random();

    for (var contrada in contradeCPU) {
      if (fantiniDisponibili.isEmpty) break;

      // Ordina i fantini disponibili per valore complessivo
      fantiniDisponibili.sort((a, b) {
        final scoreA = a.abilitaGuida + a.abilitaMossa + (a.paliiVinti * 0.5);
        final scoreB = b.abilitaGuida + b.abilitaMossa + (b.paliiVinti * 0.5);
        return scoreB.compareTo(scoreA);
      });

      // La CPU prende uno dei migliori fantini con un piccolo margine di casualità
      final indexScelta = min(random.nextInt(2), fantiniDisponibili.length - 1);
      final fantinoScelto = fantiniDisponibili.removeAt(indexScelta);

      ingaggi[contrada.id] = fantinoScelto;
    }

    notifyListeners();
  }
}