class PosizioneCorsa {
  final String contradaId;
  final String nomeContrada;
  final String nomeCavallo;
  final String nomeFantino;

  int postoAiCanapi;     // Da 1 a 9 (Canapi) o 10 (Rincorsa)
  double metriPercorsi;  // Distanza totale (1 giro = ~330m, 3 giri = ~1000m)
  bool isScosso;         // True se il fantino è caduto
  bool isCaduto;         // True se il cavallo è finito fuori corsa

  PosizioneCorsa({
    required this.contradaId,
    required this.nomeContrada,
    required this.nomeCavallo,
    required this.nomeFantino,
    required this.postoAiCanapi,
    this.metriPercorsi = 0.0,
    this.isScosso = false,
    this.isCaduto = false,
  });

  int get giroAttuale {
    if (metriPercorsi >= 990) return 3;
    return (metriPercorsi / 330).floor() + 1;
  }
}

