// lib/screens/roll_dice_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/dice_roll.dart';
import '../services/firestore_service.dart';

/// Taverna dos Dados.
/// Escolhe tipo (D4..D100) e quantidade, rola e SALVA no Firestore (RF003).
class RollDiceScreen extends StatefulWidget {
  const RollDiceScreen({super.key});

  @override
  State<RollDiceScreen> createState() => _RollDiceScreenState();
}

class _RollDiceScreenState extends State<RollDiceScreen> {
  final _fs = FirestoreService();
  final _tipos = [4, 6, 8, 10, 12, 20, 100];
  int _tipoSelecionado = 20;
  int _quantidade = 1;
  List<int> _resultados = [];
  int _total = 0;

  Future<void> _rolar() async {
    final rng = Random();
    final res = List.generate(_quantidade, (_) => rng.nextInt(_tipoSelecionado) + 1);
    final total = res.fold<int>(0, (a, b) => a + b);

    setState(() {
      _resultados = res;
      _total = total;
    });

    // Salva a rolagem (RF003).
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await _fs.addRolagem(DiceRoll(
        id: '',
        uid: uid,
        tipoDado: _tipoSelecionado,
        quantidade: _quantidade,
        resultados: res,
        total: total,
      ));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Rolagem salva no historico!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Erro ao salvar rolagem: $e'),
            backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Taverna dos Dados')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Row(
              children: [
                const Text('Tipo: '),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _tipoSelecionado,
                  items: _tipos
                      .map((t) =>
                          DropdownMenuItem(value: t, child: Text('D$t')))
                      .toList(),
                  onChanged: (v) => setState(() => _tipoSelecionado = v!),
                ),
                const Spacer(),
                const Text('Qtd: '),
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () => setState(
                      () => _quantidade = (_quantidade - 1).clamp(1, 20)),
                ),
                Text('$_quantidade', style: const TextStyle(fontSize: 18)),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => setState(
                      () => _quantidade = (_quantidade + 1).clamp(1, 20)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.deepPurple.shade50,
                border: Border.all(color: Colors.deepPurple, width: 4),
              ),
              child: Text(
                _resultados.isEmpty ? '-' : '$_total',
                style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple),
              ),
            ),
            const SizedBox(height: 12),
            if (_resultados.isNotEmpty)
              Text('Dados: ${_resultados.join(", ")}',
                  style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _rolar,
              style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
              icon: const Icon(Icons.casino),
              label: Text('Rolar ${_quantidade}d$_tipoSelecionado',
                  style: const TextStyle(fontSize: 18)),
            ),
            const Divider(height: 40),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Historico recente',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: StreamBuilder<List<DiceRoll>>(
                stream: _fs.streamRolagens(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final rolagens = snapshot.data ?? [];
                  if (rolagens.isEmpty) {
                    return const Center(child: Text('Sem rolagens ainda.'));
                  }
                  return ListView(
                    children: rolagens
                        .map((r) => ListTile(
                              dense: true,
                              leading: const Icon(Icons.history),
                              title: Text(
                                  '${r.quantidade}d${r.tipoDado} = ${r.total}'),
                              subtitle: Text(r.resultados.join(', ')),
                            ))
                        .toList(),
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
