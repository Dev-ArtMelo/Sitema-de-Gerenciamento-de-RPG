// lib/screens/edit_character_screen.dart
import 'package:flutter/material.dart';
import '../models/character.dart';
import '../services/firestore_service.dart';

/// RF004 - Atualização de personagem no Firestore.
class EditCharacterScreen extends StatefulWidget {
  final Character character;
  const EditCharacterScreen({super.key, required this.character});

  @override
  State<EditCharacterScreen> createState() => _EditCharacterScreenState();
}

class _EditCharacterScreenState extends State<EditCharacterScreen> {
  final _fs = FirestoreService();
  late TextEditingController _nameController;
  late TextEditingController _classController;
  late TextEditingController _levelController;
  late TextEditingController _hpController;
  late TextEditingController _manaController;
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.character.name);
    _classController = TextEditingController(text: widget.character.charClass);
    _levelController =
        TextEditingController(text: widget.character.level.toString());
    _hpController = TextEditingController(text: widget.character.hp.toString());
    _manaController =
        TextEditingController(text: widget.character.mana.toString());
  }

  Future<void> _update() async {
    setState(() => _carregando = true);
    try {
      final atualizado = Character(
        id: widget.character.id,
        uid: widget.character.uid,
        name: _nameController.text.trim(),
        charClass: _classController.text.trim(),
        level: int.tryParse(_levelController.text) ?? widget.character.level,
        hp: int.tryParse(_hpController.text) ?? widget.character.hp,
        mana: int.tryParse(_manaController.text) ?? widget.character.mana,
      );
      await _fs.updatePersonagem(widget.character.id, atualizado);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Personagem atualizado!'),
            backgroundColor: Colors.blue));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Falha ao atualizar: $e'),
            backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar Personagem')),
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
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50)),
              onPressed: _carregando ? null : _update,
              child: _carregando
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Atualizar Personagem'),
            ),
          ],
        ),
      ),
    );
  }
}
