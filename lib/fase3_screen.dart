import 'package:flutter/material.dart';
import 'models.dart';
import 'fase3_controller.dart';

class Fase3Screen extends StatefulWidget {
  final Fase3Controller controller;
  final VoidCallback onFaseCompletata; // Passa alla Fase 4 (Corsa del Palio)

  const Fase3Screen({
    super.key,
    required this.controller,
    required this.onFaseCompletata,
  });

  @override
  State<Fase3Screen> createState() => _Fase3ScreenState();
}

class _Fase3ScreenState extends State<Fase3Screen> {
  String? _contradaSelezionataPerScelta;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final umaneDaScegliere = ctrl.contradeUmaneDaScegliere;

        return Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAlignment.stretch,
              children: [
                // Intestazione
                Text(
                  'Fase 3: Scelta dei Fantini',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ingaggio dei fantini per il Palio. I giocatori umani scelgono per primi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 16),

                // BOX SCELTA GIOCATORE UMANO (Se ce ne sono da scegliere)
                if (umaneDaScegliere.isNotEmpty) ...[
                  Card(
                    color: Colors.amber.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.amber.shade700, width: 1.5),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.person_pin, color: Colors.amber.shade900),
                              const SizedBox(width: 8),
                              Text(
                                'Tocca a te! (${umaneDaScegliere.length} contrade da gestire)',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber.shade900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          DropdownButton<String>(
                            isExpanded: true,
                            hint: const Text('Seleziona la tua Contrada da completare'),
                            value: _contradaSelezionataPerScelta ??
                                (umaneDaScegliere.isNotEmpty ? umaneDaScegliere.first.id : null),
                            items: umaneDaScegliere.map((c) {
                              final cavallo = ctrl.assegnazioniCavalli[c.id];
                              return DropdownMenuItem(
                                value: c.id,
                                child: Text('${c.nomeCompleto} (Cavallo: ${cavallo?.nome ?? "N/D"})'),
                              );
                            }).toList(),
                            onChanged: (val) {
                              setState(() {
                                _contradaSelezionataPerScelta = val;
                              });
                            },
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () {
                              final targetId = _contradaSelezionataPerScelta ?? umaneDaScegliere.first.id;
                              _mostraDialogSceltaFantino(context, ctrl, targetId);
                            },
                            icon: const Icon(Icons.handshake),
                            label: const Text('Scegli Fantino dalla Lista'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // TABELLA DELLE 10 CONTRADE E RELATIVI INGAGGI
                Expanded(
                  child: ListView.builder(
                    itemCount: ctrl.contradeInPiazza.length,
                    itemBuilder: (context, index) {
                      final contrada = ctrl.contradeInPiazza[index];
                      final cavallo = ctrl.assegnazioniCavalli[contrada.id];
                      final fantino = ctrl.ingaggi[contrada.id];
                      final eUmano = ctrl.isContradaUmana(contrada.id);

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        color: eUmano ? Colors.amber.shade50 : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: fantino != null ? Colors.green.shade100 : Colors.grey.shade200,
                            child: Icon(
                              Icons.sports_score,
                              color: fantino != null ? Colors.green.shade800 : Colors.grey,
                            ),
                          ),
                          title: Text(
                            contrada.nomeCompleto,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Cavallo: ${cavallo?.nome ?? "-"}\nFantino: ${fantino?.nomeCompletoFormatted ?? "In attesa di ingaggio..."}',
                          ),
                          isThreeLine: true,
                          trailing: fantino == null && !eUmano
                              ? const Chip(
                                  label: Text('CPU', style: TextStyle(fontSize: 10)),
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // PULSANTI DI AZIONE
                if (umaneDaScegliere.isEmpty && !ctrl.completata)
                  ElevatedButton.icon(
                    onPressed: () => ctrl.eseguiScelteCPU(),
                    icon: const Icon(Icons.smart_toy),
                    label: const Text('Completa Scelte Automatiche (CPU)'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),

                if (ctrl.completata)
                  ElevatedButton.icon(
                    onPressed: widget.onFaseCompletata,
                    icon: const Icon(Icons.flag),
                    label: const Text('Tutto Pronto: Vai alla Corsa (Fase 4)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Dialog per permettere al giocatore umano di selezionare il fantino
  void _mostraDialogSceltaFantino(
    BuildContext context,
    Fase3Controller ctrl,
    String contradaId,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Seleziona Fantino'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: ctrl.fantiniDisponibili.length,
              itemBuilder: (context, index) {
                final f = ctrl.fantiniDisponibili[index];
                return ListTile(
                  title: Text(
                    f.nomeCompletoFormatted,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Guida: ${f.abilitaGuida.toInt()}/10 | Mossa: ${f.abilitaMossa.toInt()}/10 | Vittorie: ${f.paliiVinti}',
                  ),
                  onTap: () {
                    ctrl.ingaggiaFantinoUmano(
                      contradaId: contradaId,
                      fantino: f,
                    );
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annulla'),
            ),
          ],
        );
      },
    );
  }
}