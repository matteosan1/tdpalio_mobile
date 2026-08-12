import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart'; // Sostituisci con il file dove sono definiti i tuoi modelli

class NuovoGiocatoreScreen extends StatefulWidget {
  final List<Contrada> tutteLeContrade;
  final List<Giocatore> giocatoriEsistenti;
  final Function(Giocatore nuovoGiocatore) onGiocatoreCreato;

  const NuovoGiocatoreScreen({
    super.key,
    required this.tutteLeContrade,
    required this.giocatoriEsistenti,
    required this.onGiocatoreCreato,
  });

  @override
  State<NuovoGiocatoreScreen> createState() => _NuovoGiocatoreScreenState();
}

class _NuovoGiocatoreScreenState extends State<NuovoGiocatoreScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomeController = TextEditingController();

  Contrada? _contradaEstratta;
  bool _estrazioneEffettuata = false;

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  /// Restituisce la lista di Contrade non ancora assegnate ad alcun giocatore
  List<Contrada> _getContradeDisponibili() {
    // Raccoglie gli id delle contrade già usate
    final idsAssegnati = widget.giocatoriEsistenti
        .where((g) => g.contrada != null)
        .map((g) => g.contrada!)
        .toSet();

    // Filtra mantenendo solo quelle non assegnate
    return widget.tutteLeContrade
        .where((c) => !idsAssegnati.contains(c.id))
        .toList();
  }

  /// Effettua l'estrazione casuale tra quelle disponibili
  void _estraiEAssegnaContrada() {
    if (!_formKey.currentState!.validate()) return;

    final disponibili = _getContradeDisponibili();

    if (disponibili.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tutte le Contrade sono già state assegnate!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Estrazione casuale
    final random = Random();
    final contradaScelta = disponibili[random.nextInt(disponibili.length)];

    setState(() {
      _contradaEstratta = contradaScelta;
      _estrazioneEffettuata = true;
    });
  }

  /// Conferma il giocatore e notifica il genitore / salva il dato
  void _confermaGiocatore() {
    if (_contradaEstratta == null) return;

    final nuovoGiocatore = Giocatore(
      nome: _nomeController.text.trim(),
      contrada: _contradaEstratta!.id,
    );

    widget.onGiocatoreCreato(nuovoGiocatore);

    // Torna alla schermata precedente o mostra un feedback
    Navigator.of(context).pop(nuovoGiocatore);
  }

  @override
  Widget build(BuildContext context) {
    final contradeDisponibiliCount = _getContradeDisponibili().length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuovo Giocatore'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAlignment.stretch,
            children: [
              // Info Contrade rimanenti
              Card(
                color: Colors.blueGrey.shade50,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.blueGrey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.blueGrey),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Contrade ancora disponibili: $contradeDisponibiliCount su ${widget.tutteLeContrade.length}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Campo Nome Giocatore
              TextFormField(
                controller: _nomeController,
                enabled: !_estrazioneEffettuata,
                decoration: InputDecoration(
                  labelText: 'Nome Giocatore',
                  hintText: 'Inserisci il tuo nome o nickname',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Inserisci un nome valido';
                  }
                  if (widget.giocatoriEsistenti.any((g) =>
                      g.nome.toLowerCase() == value.trim().toLowerCase())) {
                    return 'Esiste già un giocatore con questo nome';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Bottone di Estrazione
              if (!_estrazioneEffettuata)
                ElevatedButton.icon(
                  onPressed: contradeDisponibiliCount > 0
                      ? _estraiEAssegnaContrada
                      : null,
                  icon: const Icon(Icons.casino),
                  label: const Text('Estrai Contrada'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

              // Risultato Estrazione
              if (_estrazioneEffettuata && _contradaEstratta != null) ...[
                Card(
                  elevation: 4,
                  color: Theme.of(context).primaryColorContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        const Text(
                          'CONTRADA ESTRATTA',
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _contradaEstratta!.nomeCompleto,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [
                            Chip(
                              label: Text('Popolo: ${_contradaEstratta!.popolo}'),
                            ),
                            Chip(
                              label: Text('Cuffia: ${_contradaEstratta!.cuffia}'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Bottoni di conferma o ri-estrazione (opzionale)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _estrazioneEffettuata = false;
                            _contradaEstratta = null;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Annulla'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _confermaGiocatore,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Conferma'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}