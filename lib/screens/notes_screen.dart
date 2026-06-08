// lib/screens/notes_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/note.dart';
import '../services/firestore_service.dart';

/// Anotacoes de campanha - 4a colecao (RF003/RF004/RF005).
class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Anotacoes de Campanha')),
      body: StreamBuilder<List<Note>>(
        stream: fs.streamNotes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }
          final notes = snapshot.data ?? [];
          if (notes.isEmpty) {
            return const Center(
                child: Text('Nenhuma anotacao.\nToque em + para criar.',
                    textAlign: TextAlign.center));
          }
          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, i) {
              final n = notes[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.sticky_note_2),
                  title: Text(n.titulo),
                  subtitle: Text('${n.categoria}\n${n.conteudo}'),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () => _dialog(context, fs, note: n),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            size: 20, color: Colors.red),
                        onPressed: () => fs.deleteNote(n.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _dialog(context, fs),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _dialog(BuildContext context, FirestoreService fs, {Note? note}) {
    final tituloCtrl = TextEditingController(text: note?.titulo ?? '');
    final conteudoCtrl = TextEditingController(text: note?.conteudo ?? '');
    final categoriaCtrl =
        TextEditingController(text: note?.categoria ?? 'Geral');
    final editando = note != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(editando ? 'Editar anotacao' : 'Nova anotacao'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: tituloCtrl,
                  decoration: const InputDecoration(labelText: 'Titulo')),
              TextField(
                  controller: categoriaCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Categoria (Missao, NPC, Local...)')),
              TextField(
                  controller: conteudoCtrl,
                  decoration: const InputDecoration(labelText: 'Conteudo'),
                  maxLines: 4),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (tituloCtrl.text.isEmpty) return;
              final uid = FirebaseAuth.instance.currentUser!.uid;
              final nova = Note(
                id: note?.id ?? '',
                uid: uid,
                titulo: tituloCtrl.text.trim(),
                conteudo: conteudoCtrl.text.trim(),
                categoria: categoriaCtrl.text.trim().isEmpty
                    ? 'Geral'
                    : categoriaCtrl.text.trim(),
              );
              try {
                if (editando) {
                  await fs.updateNote(note.id, nova);
                } else {
                  await fs.addNote(nova);
                }
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                          editando ? 'Anotacao atualizada!' : 'Anotacao criada!'),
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
