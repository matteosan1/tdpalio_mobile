import 'models.dart';
import 'services.dart';

enum FaseGioco {
  setupGiocatori,       // Registrazione giocatori e assegnazione Contrade
  estrazioneContrade,   // Fase 1: Estrazione delle 10 Contrade (7 di diritto + 3 a sorte)
  tratta,               // Fase 2: Scelta dei 10 cavalli e assegnazione casuale (Tratta)
  sceltaFantini,        // Fase 3: Scelta del fantino (Giocatore umano o CPU)
  corsaPalio,           // Fase 4: Corsa del Palio e proclamazione vincitore
  finePalio,            // Resoconto e preparazione al Palio successivo
}

class GiocoState {
  FaseGioco faseAttuale;
  int numeroPalio;

  final List<Contrada> tutteLeContrade;
  final List<Cavallo> tuttiICavalli;
  final List<Fantino> tuttiIFantini;
  final List<Giocatore> giocatori;

  // Dati della Carriera/Palio corrente 
  List<Contrada> contradeInPiazza;
  Map<String, Cavallo> assegnazioniCavalli;
  Map<String, Fantino> assegnazioniFantini;
  // Contrada? vincitoreUltimoPalio;

  GiocoState({
    required this.tutteLeContrade,
    required this.tuttiICavalli,
    required this.tuttiIFantini,
    required this.giocatori,
    this.faseAttuale = FaseGioco.setupGiocatori,
    this.numeroPalio = 1,
    List<Contrada>? contradeInPiazza,
    Map<String, Cavallo>? assegnazioniCavalli,
    Map<String, Fantino>? assegnazioniFantini,
  })  : contradeInPiazza = contradeInPiazza ?? [],
        assegnazioniCavalli = assegnazioniCavalli ?? {},
        assegnazioniFantini = assegnazioniFantini ?? {};

  static Future<GiocoState> caricaDaJson({List<Giocatore>? giocatoriIniziali}) async {
    final contrade = await DefaultDataService.caricaContradeDaJson();
    final cavalli = await DefaultDataService.caricaCavalliDaJson();
    final fantini = await DefaultDataService.caricaFantiniDaJson();

    return GiocoState(
      tutteLeContrade: contrade,
      tuttiICavalli: cavalli,
      tuttiIFantini: fantini,
      giocatori: giocatoriIniziali ?? [],
    );
  }

  /// Resetta i dati del ciclo per preparare il Palio successivo
  void resettaPerNuovoPalio() {
    numeroPalio++;
    contradeInPiazza.clear();
    assegnazioniCavalli.clear();
    assegnazioniFantini.clear();
    // vincitoreUltimoPalio = null;
    faseAttuale = FaseGioco.estrazioneContrade;
  }
}