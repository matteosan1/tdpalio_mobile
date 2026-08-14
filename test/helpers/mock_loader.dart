import 'dart:convert';
import 'dart:io';
import 'package:tdpalio_mobile/lib/models.dart';

class MockDataLoader {
  static Future<String> _readJsonFile(String fileName) async {
    final file = File('test/fixtures/$fileName');
    return await file.readAsString();
  }

  static Future<List<Fantino>> loadFantini() async {
    final jsonString = await _readJsonFile('fantini.json');
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((j) => Fantino.fromJson(j)).toList();
  }

  static Future<List<Accoppiata>> loadAccoppiate() async {
    final jsonString = await _readJsonFile('accoppiate.json');
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((j) => Accoppiata.fromJson(j)).toList();
  }
}