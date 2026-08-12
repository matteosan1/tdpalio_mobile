import 'package:flutter/material.dart';
import 'game_controller.dart';
import 'game_state.dart';
import 'fase1_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({ super.key });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final state = controller.state;

    return Scaffold(
      appBar: AppBar(
        title: Text('Palio n° ${state.numeroPalio} - ${state.faseAttuale.name.toUpperCase()}'),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        // Passiamo sia la fase che il controller al metodo helper
        child: _buildVistaFase(state.faseAttuale, controller),
      ),
    );
  }

  Widget _buildVistaFase(FaseGioco fase, GameController controller) {
    switch (fase) {
      case FaseGioco.estrazioneContrade:
        return Fase1Screen(
          key: const ValueKey('fase1')
        );
      case FaseGioco.tratta:
        return _Fase2TrattaWidget(
          key: const ValueKey('fase2'),
          controller: controller,
        );
      case FaseGioco.sceltaFantini:
        return _Fase3FantiniWidget(
          key: const ValueKey('fase3'),
          controller: controller,
        );
      case FaseGioco.corsaPalio:
        return _Fase4CorsaWidget(
          key: const ValueKey('fase4'),
          controller: controller,
        );
      case FaseGioco.finePalio:
        return _FaseFinePalioWidget(
          key: const ValueKey('faseFine'),
          controller: controller,
        );
      default:
        return const Center(
          key: ValueKey('faseDefault'),
          child: Text('Fase non valida'),
        );
    }
  }
}