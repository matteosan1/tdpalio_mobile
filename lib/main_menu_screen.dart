import 'package:flutter/material.dart';
import 'game_controller.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({ super.key });

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Principale'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Contrade caricate nel database: ${controller.tutteLeContrade.length}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Inizia il gioco passandolo alla fase 1...
              },
              child: const Text('Nuovo Palio'),
            ),
          ],
        ),
      ),
    );
  }
}

// class _MainMenuScreenState extends State<MainMenuScreen> {
//   final List<Giocatore> _giocatoriCorrenti = [];

//   Future<void> _apriAggiungiGiocatore() async {
//     final nuovoGiocatore = await Navigator.of(context).push<Giocatore>(
//       MaterialPageRoute(
//         builder: (context) => NuovoGiocatoreScreen(
//           tutteLeContrade: widget.tutteLeContrade,
//           giocatoriEsistenti: _giocatoriCorrenti,
//           onGiocatoreCreato: (giocatore) {
//             setState(() {
//               _giocatoriCorrenti.add(giocatore);
//             });
//           },
//         ),
//       ),
//     );

//     if (nuovoGiocatore != null && mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             'Giocatore ${nuovoGiocatore.nome} registrato!',
//           ),
//           backgroundColor: Colors.green.shade700,
//         ),
//       );
//     }
//   }

//   /// Avvia una nuova partita azzerando i giocatori correnti
//   void _nuovoGioco() {
//     if (_giocatoriCorrenti.isNotEmpty) {
//       showDialog(
//         context: context,
//         builder: (context) => AlertDialog(
//           title: const Text('Nuova Partita'),
//           content: const Text(
//             'Vuoi azzerare i giocatori correnti e iniziare da capo?',
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Annulla'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 setState(() {
//                   _giocatoriCorrenti.clear();
//                 });
//                 _apriAggiungiGiocatore();
//               },
//               child: const Text('Inizia'),
//             ),
//           ],
//         ),
//       );
//     } else {
//       _apriAggiungiGiocatore();
//     }
//   }

//   /// Avvia la sessione di gioco con i giocatori registrati
//   void _avviaPartita() {
//     if (_giocatoriCorrenti.isEmpty) return;

//     // TODO: Naviga alla schermata principale di gioco
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Partita avviata con ${_giocatoriCorrenti.length} giocatori!'),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Gioco delle Contrade'),
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAlignment.stretch,
//           children: [
//             // Intestazione / Stato gioco
//             Card(
//               elevation: 2,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   children: [
//                     Text(
//                       'Giocatori Registrati: ${_giocatoriCorrenti.length}',
//                       style: Theme.of(context).textTheme.titleMedium,
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       'Contrade disponibili: ${widget.tutteLeContrade.length - _giocatoriCorrenti.length} su ${widget.tutteLeContrade.length}',
//                       style: Theme.of(context).textTheme.bodySmall,
//                     ),
//                   ],
//                 ),
//               ),
//             ),

//             const SizedBox(height: 16),

//             // Lista dei giocatori già aggiunti
//             Expanded(
//               child: _giocatoriCorrenti.isEmpty
//                   ? const Center(
//                       child: Text(
//                         'Nessun giocatore registrato.\nPremi "Nuovo Gioco" per iniziare.',
//                         textAlign: TextAlign.center,
//                         style: TextStyle(color: Colors.grey),
//                       ),
//                     )
//                   : ListView.builder(
//                       itemCount: _giocatoriCorrenti.length,
//                       itemBuilder: (context, index) {
//                         final g = _giocatoriCorrenti[index];
//                         final contrada = widget.tutteLeContrade.firstWhere(
//                           (c) => c.id == g.contradaId,
//                           orElse: () => Contrada(
//                             id: g.contradaId,
//                             nomeCompleto: g.contradaId,
//                             popolo: '-',
//                             cuffia: 0,
//                           ),
//                         );

//                         return Card(
//                           margin: const EdgeInsets.symmetric(vertical: 4),
//                           child: ListTile(
//                             leading: CircleAvatar(
//                               child: Text('${index + 1}'),
//                             ),
//                             title: Text(
//                               g.nome,
//                               style: const TextStyle(fontWeight: FontWeight.bold),
//                             ),
//                             subtitle: Text(contrada.nomeCompleto),
//                             trailing: IconButton(
//                               icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
//                               onPressed: () {
//                                 setState(() {
//                                   _giocatoriCorrenti.removeAt(index);
//                                 });
//                               },
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//             ),

//             const SizedBox(height: 16),

//             // Pulsanti di Azione
//             ElevatedButton.icon(
//               onPressed: _nuovoGioco,
//               icon: const Icon(Icons.sports_esports),
//               label: Text(
//                 _giocatoriCorrenti.isEmpty ? 'Nuovo Gioco' : 'Aggiungi Altro Giocatore',
//               ),
//               style: ElevatedButton.styleFrom(
//                 padding: const EdgeInsets.symmetric(vertical: 16),
//                 textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//             ),

//             const SizedBox(height: 12),

//             ElevatedButton.icon(
//               onPressed: _giocatoriCorrenti.isNotEmpty ? _avviaPartita : null,
//               icon: const Icon(Icons.play_arrow),
//               label: const Text('Avvia Partita'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(vertical: 16),
//                 textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }