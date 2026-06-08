// lib/screens/search_screen.dart
import 'package:flutter/material.dart';
import '../models/character.dart';
import '../services/firestore_service.dart';
import 'character_detail_screen.dart';

/// RF006 - Tela exclusiva de pesquisa.
/// Pesquisa case-insensitive (campo nomeBusca em minusculas) e
/// permite ordenar os resultados (nome ou nivel, asc/desc).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _fs = FirestoreService();
  final _searchController = TextEditingController();

  String _ordenarPor = 'nome'; // 'nome' ou 'nivel'
  bool _descendente = false;
  bool _carregando = false;
  List<Character> _resultados = [];
  bool _jaPesquisou = false;

  Future<void> _pesquisar() async {
    setState(() => _carregando = true);
    try {
      final res = await _fs.pesquisarPersonagens(
        _searchController.text,
        ordenarPor: _ordenarPor,
        descendente: _descendente,
      );
      setState(() {
        _resultados = res;
        _jaPesquisou = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Erro na pesquisa: $e'),
            backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _pesquisar(); // carrega tudo ao abrir
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesquisar Personagens')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Buscar por nome',
                hintText: 'Ex: aragorn (nao diferencia maiusculas)',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _pesquisar,
                ),
              ),
              onSubmitted: (_) => _pesquisar(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Ordenar por: '),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _ordenarPor,
                  items: const [
                    DropdownMenuItem(value: 'nome', child: Text('Nome')),
                    DropdownMenuItem(value: 'nivel', child: Text('Nivel')),
                  ],
                  onChanged: (v) {
                    setState(() => _ordenarPor = v!);
                    _pesquisar();
                  },
                ),
                const Spacer(),
                IconButton(
                  tooltip: _descendente ? 'Decrescente' : 'Crescente',
                  icon: Icon(_descendente
                      ? Icons.arrow_downward
                      : Icons.arrow_upward),
                  onPressed: () {
                    setState(() => _descendente = !_descendente);
                    _pesquisar();
                  },
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: _carregando
                  ? const Center(child: CircularProgressIndicator())
                  : !_jaPesquisou
                      ? const SizedBox.shrink()
                      : _resultados.isEmpty
                          ? const Center(
                              child: Text('Nenhum resultado encontrado.'))
                          : ListView.builder(
                              itemCount: _resultados.length,
                              itemBuilder: (context, i) {
                                final c = _resultados[i];
                                return ListTile(
                                  leading: const CircleAvatar(
                                    backgroundColor: Colors.deepPurple,
                                    child: Icon(Icons.person,
                                        color: Colors.white),
                                  ),
                                  title: Text(c.name),
                                  subtitle: Text(
                                      'Classe: ${c.charClass} | Nivel: ${c.level}'),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => CharacterDetailScreen(
                                            character: c)),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
