import 'package:flutter/material.dart';
import 'models.dart';
import 'fase2_controller.dart';

class Fase2Screen extends StatefulWidget {
  final Fase2Controller controller;
  final List<Giocatore> giocatoriUmani;
  final VoidCallback onFaseCompletata; // Callback per procedere alla Fase 3

  const Fase2Screen({
    super.key,
    required this.controller,
    required this.giocatoriUmani,
    required this.onFaseCompletata,
  });

  @override
  State<Fase2Screen> createState() => _Fase2ScreenState();
}

class _Fase2ScreenState extends State<Fase2Screen> {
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
                // Intestazione
                Text(
                  'Fase 2: La Tratta',
                  style: Theme.of(context).headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  ctrl.sottoFase == SottoFaseTratta.selezioneLotto
                      ? 'Seleziona i 10 cavalli che comporranno il lotto.'
                      : 'Assegnazione a sorte dei cavalli alle 10 Contrade.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 16),

                // VISTA 1: SELEZIONE LOTTO 10 CAVALLI
                if (ctrl.sottoFase == SottoFaseTratta.selezioneLotto) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Selezionati: ${ctrl.lottoSelezionato.length} / 10',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => ctrl.autocompilaLotto(),
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Scelta Automatica'),
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: ctrl.rosaCavalliTotali.length,
                      itemBuilder: (context, index) {
                        final cavallo = ctrl.rosaCavalliTotali[index];
                        final selezionato = ctrl.lottoSelezionato.contains(cavallo);

                        return Card(
                          color: selezionato ? Colors.orange.shade50 : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(
                              color: selezionato ? Colors.orange : Colors.grey.shade300,
                              width: selezionato ? 2 : 1,
                            ),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: cavallo.isBombolone
                                  ? Colors.amber
                                  : Colors.grey.shade300,
                              child: Icon(
                                Icons.pets,
                                color: cavallo.isBombolone ? Colors.black : Colors.grey.shade700,
                              ),
                            ),
                            title: Row(
                              children: [
                                Text(
                                  cavallo.nome,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                if (cavallo.isBombolone) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.amber,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'BOMBOLONE',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  )
                                ]
                              ],
                            ),
                            subtitle: Text(
                              'Età: ${cavallo.eta} anni | Palii vinti: ${cavallo.corseVinte} | Vel: ${cavallo.velocita.toInt()}/10',
                            ),
                            trailing: Checkbox(
                              value: selezionato,
                              onChanged: (_) => ctrl.toggleSelezioneCavallo(cavallo),
                            ),
                            onTap: () => ctrl.toggleSelezioneCavallo(cavallo),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: ctrl.lottoSelezionato.length == 10
                        ? () => ctrl.confermaLotto()
                        : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Conferma Lotto e Vai al Sorteggio'),
                  )
                ],

                // VISTA 2: ASSEGNAZIONE A SORTE (ESTRAZIONE)
                if (ctrl.sottoFase != SottoFaseTratta.selezioneLotto) ...[
                  // Box ultimo abbinamento estratto
                  if (ctrl.ultimoCavalloEstratto != null)
                    Card(
                      color: Colors.deepOrange.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Colors.deepOrange, width: 2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            const Icon(Icons.campaign, color: Colors.deepOrange, size: 36),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAlignment.start,
                                children: [
                                  const Text(
                                    'ULTIMO ASSEGNATO:',
                                    style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '${_getNomeContrada(ctrl.ultimaContradaEstrattaId!)} ➔ ${ctrl.ultimoCavalloEstratto!.nome}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.deepOrange,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Lista delle 10 Contrade e del relativo cavallo toccato in sorte
                  Expanded(
                    child: ListView.builder(
                      itemCount: ctrl.contradeInPiazza.length,
                      itemBuilder: (context, index) {
                        final contrada = ctrl.contradeInPiazza[index];
                        final cavalloAssegnato = ctrl.assegnazioni[contrada.id];
                        final giocatore = _cercaGiocatore(contrada.id);

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: giocatore != null ? Colors.amber.shade50 : null,
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text('${index + 1}'),
                            ),
                            title: Row(
                              children: [
                                Text(
                                  contrada.nomeCompleto,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                if (giocatore != null) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    '(${giocatore.nome})',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.amber.shade900,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                ]
                              ],
                            ),
                            subtitle: Text(
                              cavalloAssegnato != null
                                  ? 'Cavallo: ${cavalloAssegnato.nome} ${cavalloAssegnato.isBombolone ? "⭐" : ""}'
                                  : 'In attesa del sorteggio...',
                              style: TextStyle(
                                color: cavalloAssegnato != null ? Colors.black87 : Colors.grey,
                                fontWeight: cavalloAssegnato != null ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                            trailing: cavalloAssegnato != null
                                ? const Icon(Icons.check_circle, color: Colors.green)
                                : const Icon(Icons.hourglass_empty, color: Colors.grey),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (ctrl.sottoFase == SottoFaseTratta.estrazione)
                    ElevatedButton.icon(
                      onPressed: ctrl.estrazioneInCorso ? null : () => ctrl.avviaAssegnazioneASorte(),
                      icon: ctrl.estrazioneInCorso
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.casino),
                      label: Text(ctrl.estrazioneInCorso ? 'Sorteggio sul palco...' : 'Avvia Assegnazione a Sorte'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 18),
                      ),
                    ),

                  if (ctrl.sottoFase == SottoFaseTratta.completata)
                    ElevatedButton.icon(
                      onPressed: widget.onFaseCompletata,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Passa alla Fase 3 (Scelta Fantini)'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 18),
                      ),
                    )
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Giocatore? _cercaGiocatore(String contradaId) {
    try {
      return widget.giocatoriUmani.firstWhere((g) => g.contradaId == contradaId);
    } catch (_) {
      return null;
    }
  }

  String _getNomeContrada(String id) {
    return widget.controller.contradeInPiazza
        .firstWhere((c) => c.id == id, orElse: () => Contrada(id: id, nomeCompleto: id, popolo: ''))
        .nomeCompleto;
  }
}