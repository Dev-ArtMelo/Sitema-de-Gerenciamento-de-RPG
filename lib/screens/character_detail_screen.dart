// lib/screens/character_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/character.dart';
import '../models/item.dart';
import '../services/firestore_service.dart';
import 'edit_character_screen.dart';

/// Detalhe do personagem + inventario.
/// RF005: lista os itens em tempo real (StreamBuilder - 2a colecao).
/// RF003/RF004: insere e atualiza itens.
class CharacterDetailScreen extends StatelessWidget {
  final Character character;
  const CharacterDetailScreen({super.key, required this.character});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: Text(character.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Editar ficha',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => EditCharacterScreen(character: character)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Excluir',
            onPressed: () async {
              await fs.deletePersonagem(character.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Personagem excluido.'),
                    backgroundColor: Colors.red));
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ficha Tecnica',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary)),
                    const Divider(),
                    Text('Classe: ${character.charClass}',
                        style: const TextStyle(fontSize: 16)),
                    Text('Nivel: ${character.level}',
                        style: const TextStyle(fontSize: 16)),
                    Text('HP: ${character.hp}   |   Mana: ${character.mana}',
                        style: const TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Inventario',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar item'),
                  onPressed: () => _dialogItem(context, fs),
                ),
              ],
            ),
            Expanded(
              child: StreamBuilder<List<Item>>(
                stream: fs.streamItens(character.id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Erro: ${snapshot.error}'));
                  }
                  final itens = snapshot.data ?? [];
                  if (itens.isEmpty) {
                    return const Center(child: Text('Inventario vazio.'));
                  }
                  return ListView.builder(
                    itemCount: itens.length,
                    itemBuilder: (context, i) {
                      final item = itens[i];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.inventory_2),
                          title: Text(item.nome),
                          subtitle: Text(
                              '${item.tipo} | Qtd: ${item.quantidade} | Peso: ${item.peso}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, size: 20),
                                onPressed: () =>
                                    _dialogItem(context, fs, item: item),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    size: 20, color: Colors.red),
                                onPressed: () => fs.deleteItem(item.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Dialog para inserir (RF003) ou editar (RF004) um item do inventario.
  void _dialogItem(BuildContext context, FirestoreService fs, {Item? item}) {
    final nomeCtrl = TextEditingController(text: item?.nome ?? '');
    final tipoCtrl = TextEditingController(text: item?.tipo ?? 'Misc');
    final qtdCtrl =
        TextEditingController(text: (item?.quantidade ?? 1).toString());
    final pesoCtrl = TextEditingController(text: (item?.peso ?? 0).toString());
    final editando = item != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(editando ? 'Editar item' : 'Novo item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nomeCtrl,
                  decoration: const InputDecoration(labelText: 'Nome')),
              TextField(
                  controller: tipoCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Tipo (Arma, Pocao...)')),
              TextField(
                  controller: qtdCtrl,
                  decoration: const InputDecoration(labelText: 'Quantidade'),
                  keyboardType: TextInputType.number),
              TextField(
                  controller: pesoCtrl,
                  decoration: const InputDecoration(labelText: 'Peso'),
                  keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (nomeCtrl.text.isEmpty) return;
              final uid = FirebaseAuth.instance.currentUser!.uid;
              final novo = Item(
                id: item?.id ?? '',
                uid: uid,
                personagemId: character.id,
                nome: nomeCtrl.text.trim(),
                tipo: tipoCtrl.text.trim(),
                quantidade: int.tryParse(qtdCtrl.text) ?? 1,
                peso: double.tryParse(pesoCtrl.text) ?? 0,
              );
              try {
                if (editando) {
                  await fs.updateItem(item.id, novo);
                } else {
                  await fs.addItem(novo);
                }
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(editando
                          ? 'Item atualizado!'
                          : 'Item adicionado!'),
                      backgroundColor: Colors.green));
                }
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Erro: $e'),
                      backgroundColor: Colors.red));
                }
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}
