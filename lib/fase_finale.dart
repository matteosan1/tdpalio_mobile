class _FaseFinePalioWidget extends StatelessWidget {
  final GameController controller;
  const _FaseFinePalioWidget({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Ha vinto la Contrada: ${controller.state.vincitoreUltimoPalio?.nomeCompleto}'),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => controller.avviaNuovoPalio(),
            child: const Text('Prepara Prossimo Palio (Ripartisci dal Punto 1)'),
          ),
        ],
      ),
    );
  }
}