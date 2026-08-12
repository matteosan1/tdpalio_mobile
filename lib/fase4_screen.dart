import 'package:flutter/material.dart';
import 'fase4_controller.dart';
import 'fase4_models.dart';

class Fase4Screen extends StatefulWidget {
  final Fase4Controller controller;
  final VoidCallback onNuovoPalioRequested; // Callback per ripartire dal Punto 1

  const Fase4Screen({
    super.key,
    required this.controller,
    required this.onNuovoPalioRequested,
  });

  @override
  State<Fase4Screen> createState() => _Fase4ScreenState();
}

class _Fase4ScreenState extends State<Fase4Screen> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;

        return Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAlignment.stretch,
              children: [
                // Intestazione / Titolo
                Text(
                  'Fase 4: Il Palio in Piazza del Campo',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  _getSottotitoloStato(ctrl.statoMossa),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),

                // SCHERMATA FINALE: VINCITORE
                if (ctrl.statoMossa == StatoMossa.finita && ctrl.vincitore != null)
                  _buildCardVincitore(context, ctrl.vincitore!),

                // VISTA CLASSIFICA / MOSSA IN TEMPO REALE
                Expanded(
                  child: ListView.builder(
                    itemCount: ctrl.classificaInCorsa.length,
                    itemBuilder: (context, index) {
                      final pos = ctrl.classificaInCorsa[index];
                      final percentuale = (pos.metriPercorsi / 990.0).clamp(0.0, 1.0);

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 12,
                                        backgroundColor: index == 0 ? Colors.amber : Colors.grey.shade300,
                                        child: Text(
                                          '${index + 1}',
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        pos.nomeContrada,
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      if (pos.isScosso) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: const Text(
                                            'SCOSSO',
                                            style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                          ),
                                        )
                                      ]
                                    ],
                                  ),
                                  Text(
                                    ctrl.statoMossa == StatoMossa.pronti
                                        ? 'Canapino: ${pos.postoAiCanapi == 10 ? "Rincorsa" : pos.postoAiCanapi}'
                                        : 'Giro ${pos.giroAttuale} / 3',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${pos.nomeCavallo} (${pos.nomeFantino})',
                                style: const TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 6),

                              // Barra Progresso Avanzamento Giro/Pista
                              if (ctrl.statoMossa == StatoMossa.partiti)
                                LinearProgressIndicator(
                                  value: percentuale,
                                  backgroundColor: Colors.grey.shade200,
                                  color: index == 0 ? Colors.amber.shade800 : Colors.deepOrange,
                                  minHeight: 6,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // PULSANTI DI AZIONE
                if (ctrl.statoMossa == StatoMossa.pronti)
                  ElevatedButton.icon(
                    onPressed: () => ctrl.sganciaCanape(),
                    icon: const Icon(Icons.flag),
                    label: const Text('VIA! (Sgancia il Canape)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),

                if (ctrl.statoMossa == StatoMossa.finita)
                  ElevatedButton.icon(
                    onPressed: widget.onNuovoPalioRequested,
                    icon: const Icon(Icons.replay),
                    label: const Text('Prepara il Prossimo Palio (Punto 1)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCardVincitore(BuildContext context, PosizioneCorsa vincitore) {
    return Card(
      color: Colors.amber.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.amber.shade800, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.emoji_events, color: Colors.amber, size: 48),
            const SizedBox(height: 8),
            Text(
              'HA VINTO IL PALIO:',
              style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.bold, fontSize: 12),
            ),
            Text(
              vincitore.nomeContrada,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Cavallo: ${vincitore.nomeCavallo} ${vincitore.isScosso ? "(Scosso!)" : ""}\nFantino: ${vincitore.nomeFantino}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  String _getSottotitoloStato(StatoMossa stato) {
    switch (stato) {
      case StatoMossa.allineamento:
        return 'Allineamento delle Contrade ai Canapi...';
      case StatoMossa.pronti:
        return 'La Rincorsa sta decidendo il momento dell\'ingresso!';
      case StatoMossa.partiti:
        return 'PARTITI! 3 Giri di passione sul Tufo!';
      case StatoMossa.finita:
        return 'Corsa conclusa! Daccelo!';
    }
  }
}