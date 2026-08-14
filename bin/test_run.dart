//dart run bin/test_run.dart
import 'package:tdpalio_mobile/test/helpers/mock_loader.dart';
import 'package:tdpalio_mobile/test/mercato_engine_test.dart';
import 'package:tdpalio_mobile/asta_fantino.dart';

void main() async {
  print("--- AVVIO SIMULAZIONE MERCATO ---");
  
  final fantini = await MockDataLoader.loadFantini();
  final accoppiate = await MockDataLoader.loadAccoppiate();

  final engine = MercatoFantiniEngine(
    contradeInPiazza: accoppiate,
    fantiniDisponibili: fantini,
    budgetMedioGioco: 100000,
  );

  final risultato = engine.eseguiSessioneMercato();

  print("\n--- RISULTATO FINALE ---");
  risultato.forEach((contradaId, fantino) {
    print("Contrada ID $contradaId -> Fantino: ${fantino.soprannome}");
  });
}