import 'package:test/test.dart';

import 'package:tdpalio_mobile/asta_fantino.dart';
import 'package:tdpalio_mobile/models.dart';
import 'helpers/mock_loader.dart';

// dart test test/mercato_engine_test.dart

void main() {
  late List<Fantino> fantini;
  late List<Accoppiata> accoppiate;
  const int budgetMedioTest = 100000;

  // Caricamento dei Mock JSON prima dell'esecuzione dei test
  setUp(() async {
    fantini = await MockDataLoader.loadFantini();
    accoppiate = await MockDataLoader.loadAccoppiate();
  });

  group('AstaEvaluator Unit Tests', () {
    test('valoreMercatoBase calcola un valore coerente con la bravura', () {
      final fantinoTop = fantini.firstWhere((f) => f.soprannome == 'Tittia');
      final accoppiata = accoppiate.first;

      final vBase = AstaEvaluator.valoreMercatoBase(
        fantino: fantinoTop,
        cavallo: accoppiata.cavallo,
        budgetMedio: budgetMedioTest,
      );

      expect(vBase, isPositive);
      expect(vBase, isA<int>());
    });

    test('fracBudgetPerFantino rispetta sempre i limiti tra 0.15 e 0.80', () {
      final acc = accoppiate.first;
      final perc = AstaEvaluator.fracBudgetPerFantino(
        contrada: acc.contrada,
        cavallo: acc.cavallo,
      );

      expect(perc, greaterThanOrEqualTo(0.15));
      expect(perc, lessThanOrEqualTo(0.80));
    });
  });

  group('MercatoFantiniEngine Integration Tests', () {
    test('Tutte le contrade in piazza ottengono un fantino senza duplicati', () {
      final engine = MercatoFantiniEngine(
        contradeInPiazza: accoppiate,
        fantiniDisponibili: fantini,
        budgetMedioGioco: budgetMedioTest,
      );

      final MappaEsiti = engine.eseguiSessioneMercato();

      // Verifiche principali:
      // 1. Ogni contrada ha assegnato esattamente un fantino
      expect(MappaEsiti.length, equals(accoppiate.length));

      // 2. Nessun fantino è stato ingaggiato da due contrade diverse
      final fantiniIngaggiatiIds = MappaEsiti.values.map((f) => f.id).toList();
      final idsUnici = fantiniIngaggiatiIds.toSet();
      expect(fantiniIngaggiatiIds.length, equals(idsUnici.length));
    });
  });
}