// lib/screens/add_character_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/character.dart';
import '../services/firestore_service.dart';

/// RF003 - Inserção de personagem no Firestore (colecao `personagens`).
class AddCharacterScreen extends StatefulWidget {
  const AddCharacterScreen({super.key});

  @override
  State<AddCharacterScreen> createState() => _AddCharacterScreenState();
}

class _AddCharacterScreenState extends State<AddCharacterScreen> {
  final _fs = FirestoreService();
  final _nameController = TextEditingController();
  final _classController = TextEditingController();
  final _levelController = TextEditingController(text: '1');
  final _hpController = TextEditingController(text: '10');
  final _manaController = TextEditingController(text: '0');
  bool _carregando = false;

  Future<void> _save() async {
    if (_nameController.text.isEmpty ||
        _classController.text.isEmpty ||
        _levelController.text.isEmpty) {
      _snack('Preencha nome, classe e nivel!', Colors.red);
      return;
    }

    setState(() => _carregando = true);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final novo = Character(
        id: '',
        uid: uid,
        name: _nameController.text.trim(),
        charClass: _classController.text.trim(),
        level: int.tryParse(_levelController.text) ?? 1,
        hp: int.tryParse(_hpController.text) ?? 10,
        mana: int.tryParse(_manaController.text) ?? 0,
      );
      await _fs.addPersonagem(novo);
      if (mounted) {
        _snack('Personagem criado com sucesso!', Colors.green);
        Navigator.pop(context);
      }
    } catch (e) {
      _snack('Erro ao salvar: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _snack(String msg, Color cor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: cor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Personagem')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                  labelText: 'Nome', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _classController,
              decoration: const InputDecoration(
                  labelText: 'Classe', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _levelController,
              decoration: const InputDecoration(
                  labelText: 'Nivel', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _hpController,
                    decoration: const InputDecoration(
                        labelText: 'HP (Vida)', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _manaController,
                    decoration: const InputDecoration(
                        labelText: 'Mana', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              onPressed: _carregando ? null : _save,
              child: _carregando
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Salvar Personagem'),
            ),
          ],
        ),
      ),
    );
  }
}
