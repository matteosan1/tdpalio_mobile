import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'models.dart';

class DefaultDataService {
  static Future<List<Contrada>> caricaContradeDaJson() async {
    try {
      final String response = await rootBundle.loadString('assets/data/contrade.json');
      final List<dynamic> data = jsonDecode(response);
      return data.map((json) => Contrada.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Errore caricamento contrade default: $e');
      return [];
    }
  }

  static Future<List<Cavallo>> caricaCavalliDaJson() async {
    try {
      final String response = await rootBundle.loadString('assets/data/cavalli.json');
      final List<dynamic> data = jsonDecode(response);
      return data.map((json) => Cavallo.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Errore caricamento cavalli default: $e');
      return [];
    }
  }

  static Future<List<Fantino>> caricaFantiniDaJson() async {
    try {
      final String response = await rootBundle.loadString('assets/data/fantini.json');
      final List<dynamic> data = jsonDecode(response);
      return data.map((json) => Fantino.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Errore caricamento fantini default: $e');
      return [];
    }
  }
}