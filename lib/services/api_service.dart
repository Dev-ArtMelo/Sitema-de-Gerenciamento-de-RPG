// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

/// RF007 - Consumo de API REST publica.
/// Usa a D&D 5e API (https://www.dnd5eapi.co/) para listar magias,
/// dentro do tema RPG do aplicativo.
class ApiService {
  static const String _base = 'https://www.dnd5eapi.co/api';

  /// Lista resumida de magias (nome + index).
  Future<List<SpellSummary>> listarMagias() async {
    final resp = await http.get(Uri.parse('$_base/spells'));
    if (resp.statusCode != 200) {
      throw Exception('Falha ao consultar a API (HTTP ${resp.statusCode}).');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final results = (data['results'] as List<dynamic>);
    return results
        .map((e) => SpellSummary(
              index: e['index'] ?? '',
              name: e['name'] ?? '',
            ))
        .toList();
  }

  /// Detalhe de uma magia especifica.
  Future<SpellDetail> detalheMagia(String index) async {
    final resp = await http.get(Uri.parse('$_base/spells/$index'));
    if (resp.statusCode != 200) {
      throw Exception('Falha ao carregar detalhe (HTTP ${resp.statusCode}).');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final desc = (data['desc'] as List<dynamic>?)?.join('\n\n') ?? '';
    return SpellDetail(
      name: data['name'] ?? '',
      level: (data['level'] ?? 0) as int,
      range: data['range'] ?? '-',
      duration: data['duration'] ?? '-',
      castingTime: data['casting_time'] ?? '-',
      description: desc,
    );
  }
}

class SpellSummary {
  final String index;
  final String name;
  SpellSummary({required this.index, required this.name});
}

class SpellDetail {
  final String name;
  final int level;
  final String range;
  final String duration;
  final String castingTime;
  final String description;

  SpellDetail({
    required this.name,
    required this.level,
    required this.range,
    required this.duration,
    required this.castingTime,
    required this.description,
  });
}
