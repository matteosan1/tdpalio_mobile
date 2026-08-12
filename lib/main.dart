import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'game_screen.dart';
import 'game_controller.dart';
import 'game_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final giocoState = await GiocoState.caricaDaJson();
  final gameController = GameController(state: giocoState);

  runApp(
    ChangeNotifierProvider.value(
      value: gameController,
      child: const TDPalioApp(),
    ),
  );
}

class TDPalioApp extends StatelessWidget {
  const TDPalioApp({ super.key });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tempo di Palio Mobile',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: GameScreen(),
    );
  }
}