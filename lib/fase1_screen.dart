import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models.dart';
import 'game_controller.dart';
import 'game_state.dart';

class Fase1Screen extends StatelessWidget {
  final VoidCallback onFaseCompletata; 

  const Fase1Screen({
    super.key,
    required this.onFaseCompletata,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Leggiamo il controller e lo stato direttamente dal Provider
    final controller = context.watch<GameController>();
    final state = controller.state;

    final corronoDiDiritto = controller.contradeDiDiritto;
    final estratte = controller.contradeEstratte;
    final completata = state.contradeInPiazza.length == 10;
    final inCorso = controller.estrazioneInCorso;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAlignment.stretch,
          children: [
            // Intestazione
            Text(
              'Determinazione delle 10 Contrade',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              '7 Contrade corrono di diritto, 3 vengono estratte a sorte dalla trifora del Palazzo Pubblico.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 24),

            // Sezione 1: Le 7 di Diritto
            _buildSezioneTitle(
              context,
              title: 'Contrade di Diritto (7)',
              icon: Icons.verified,
              color: Colors.blue.shade700,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: corronoDiDiritto.map((c) {
                final eUmano = _cercaGiocatore(state.giocatori, c.id);
                return Chip(
                  avatar: CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: Text(
                      c.nomeCompleto.isNotEmpty ? c.nomeCompleto[0] : '?',
                    ),
                  ),
                  label: Text(
                    c.nomeCompleto,
                    style: TextStyle(
                      fontWeight:
                          eUmano != null ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  backgroundColor:
                      eUmano != null ? Colors.amber.shade100 : null,
                );
              }).toList(),
            ),

            const SizedBox(height: 28),

            // Sezione 2: Le 3 Estratte a Sorte
            _buildSezioneTitle(
              context,
              title: 'Contrade Estratte a Sorte (3)',
              icon: Icons.casino,
              color: Colors.deepOrange.shade700,
            ),
            const SizedBox(height: 12),

            // Griglia dei 3 bussolotti
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(3, (index) {
                final giaEstratta = index < estratte.length;
                final contrada = giaEstratta ? estratte[index] : null;
                final giocatore = contrada != null
                    ? _cercaGiocatore(state.giocatori, contrada.id)
                    : null;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  width: 100,
                  height: 110,
                  decoration: BoxDecoration(
                    color: giaEstratta
                        ? (giocatore != null
                            ? Colors.amber.shade200
                            : Colors.deepOrange.shade50)
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: giaEstratta
                          ? Colors.deepOrange
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                    boxShadow: giaEstratta
                        ? [
                            BoxShadow(
                              color: Colors.deepOrange.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : [],
                  ),
                  child: giaEstratta
                      ? Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.flag, color: Colors.deepOrange),
                              const SizedBox(height: 4),
                              Text(
                                contrada!.nomeCompleto,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (giocatore != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  '(${giocatore.nome})',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.amber.shade900,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              ]
                            ],
                          ),
                        )
                      : Center(
                          child: Text(
                            '? ${index + 1}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ),
                );
              }),
            ),

            const SizedBox(height: 32),

            // Bottoni di Azione
            if (!completata)
              ElevatedButton.icon(
                onPressed:
                    inCorso ? null : () => controller.avviaEstrazione(),
                icon: inCorso
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.shuffle),
                label: Text(
                  inCorso
                      ? 'Estrazione in corso...'
                      : 'Apre la Trifora (Estrai)',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

            if (completata) ...[
              // Resoconto finale
              Card(
                color: Colors.green.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.green.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          SizedBox(width: 8),
                          Text(
                            'Le 10 Contrade sono definite!',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Giocatori umani in piazza: ${_countGiocatoriInPiazza(state.giocatori, state.contradeInPiazza)} su ${_countUmani(state.giocatori)}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  // Notifichiamo il cambio di fase nel controller
                  controller.avanzaATratta();
                  onFaseCompletata();
                },
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Passa alla Fase 2 (La Tratta)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSezioneTitle(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Giocatore? _cercaGiocatore(List<Giocatore> giocatori, String contradaId) {
    final trovati =
        giocatori.where((g) => g.contradaId == contradaId && g.isUmano);
    return trovati.isNotEmpty ? trovati.first : null;
  }

  int _countGiocatoriInPiazza(
      List<Giocatore> giocatori, List<Contrada> contradeInPiazza) {
    return giocatori
        .where((g) =>
            g.isUmano && contradeInPiazza.any((c) => c.id == g.contradaId))
        .length;
  }

  int _countUmani(List<Giocatore> giocatori) {
    return giocatori.where((g) => g.isUmano).length;
  }
}