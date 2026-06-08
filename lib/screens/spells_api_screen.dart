// lib/screens/spells_api_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';

/// RF007 - Consumo de API REST publica (D&D 5e API).
/// Lista magias e mostra o detalhe ao tocar.
class SpellsApiScreen extends StatefulWidget {
  const SpellsApiScreen({super.key});

  @override
  State<SpellsApiScreen> createState() => _SpellsApiScreenState();
}

class _SpellsApiScreenState extends State<SpellsApiScreen> {
  final _api = ApiService();
  late Future<List<SpellSummary>> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = _api.listarMagias();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catalogo de Magias (API)')),
      body: FutureBuilder<List<SpellSummary>>(
        future: _futuro,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                  const SizedBox(height: 8),
                  Text('Falha ao consultar a API.\n${snapshot.error}',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () =>
                        setState(() => _futuro = _api.listarMagias()),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }
          final magias = snapshot.data ?? [];
          return ListView.builder(
            itemCount: magias.length,
            itemBuilder: (context, i) {
              final m = magias[i];
              return ListTile(
                leading: const Icon(Icons.auto_fix_high),
                title: Text(m.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _mostrarDetalhe(m.index),
              );
            },
          );
        },
      ),
    );
  }

  void _mostrarDetalhe(String index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => FutureBuilder<SpellDetail>(
        future: _api.detalheMagia(index),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const SizedBox(
                height: 200,
                child: Center(child: Text('Erro ao carregar detalhe.')));
          }
          final d = snapshot.data!;
          return Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(d.name,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const Divider(),
                  Text('Nivel: ${d.level}'),
                  Text('Alcance: ${d.range}'),
                  Text('Duracao: ${d.duration}'),
                  Text('Tempo de conjuracao: ${d.castingTime}'),
                  const SizedBox(height: 12),
                  Text(d.description),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
