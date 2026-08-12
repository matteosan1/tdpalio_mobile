import 'package:flutter/foundation.dart';
import 'package:tdplaio/fase1_controller.dart';
import 'models.dart';
import 'game_state.dart';


class GameController extends ChangeNotifier {
  final GiocoState state;
  Fase1Controller? estrazione;

  GameController({required this.state}) {
    _avviaFaseEstrazione();
  }

  void _avviaFaseEstrazione() {
    state.faseAttuale = FaseGioco.estrazioneContrade;

    estrazione = Fase1Controller(state: state, onStateChanged: notifyListeners);
    notifyListeners();
  }

  void passaAllaTratta(List<Cavallo> lottoSelezionato) {
    estrazione = null;
    state.faseAttuale = FaseGioco.tratta;
    
    // tratta = TrattaController(state: state, onStateChanged: notifyListeners);
    notifyListeners();
  }

  // // ---------------------------------------------------------------------------
  // // FASE 3: SCELTA DEI FANTINI (UMANI vs CPU)
  // // ---------------------------------------------------------------------------
  // /// Verifica se una contrada è controllata da un giocatore umano
  // bool isContradaUmana(String contradaId) {
  //   return state.giocatori.any((g) => g.contradaId == contradaId);
  // }

  // /// Assegna il fantino scelto da un giocatore umano
  // void assegnaFantinoUmano(String contradaId, Fantino fantino) {
  //   state.assegnazioniFantini[contradaId] = fantino;
  //   _verificaECompletaFaseFantini();
  // }

  // /// Esegue la scelta automatica (CPU) per le Contrade senza giocatore umano
  // void eseguiSceltaFantiniCPU(List<Fantino> fantiniDisponibili) {
  //   final random = Random();
  //   final disponibili = List<Fantino>.from(fantiniDisponibili);

  //   for (var contrada in state.contradeInPiazza) {
  //     if (!isContradaUmana(contrada.id) && !state.assegnazioniFantini.containsKey(contrada.id)) {
  //       if (disponibili.isNotEmpty) {
  //         final scelta = disponibili.removeAt(random.nextInt(disponibili.length));
  //         state.assegnazioniFantini[contrada.id] = scelta;
  //       }
  //     }
  //   }
  //   _verificaECompletaFaseFantini();
  // }

  // void _verificaECompletaFaseFantini() {
  //   if (state.assegnazioniFantini.length == 10) {
  //     state.faseAttuale = FaseGioco.corsaPalio;
  //   }
  //   notifyListeners();
  // }

  // // ---------------------------------------------------------------------------
  // // FASE 4: CORSA DEL PALIO
  // // ---------------------------------------------------------------------------
  // void eseguiFase4_CorsaPalio({required Contrada vincitore}) {
  //   state.vincitoreUltimoPalio = vincitore;
  //   state.faseAttuale = FaseGioco.finePalio;
  //   notifyListeners();
  // }

  // // ---------------------------------------------------------------------------
  // // RIPARTENZA DAL PUNTO 1
  // // ---------------------------------------------------------------------------
  // void avviaNuovoPalio() {
  //   state.resettaPerNuovoPalio();
  //   notifyListeners();
  // }
}