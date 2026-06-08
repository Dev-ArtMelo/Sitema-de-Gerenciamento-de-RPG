// lib/models/item.dart
import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo da coleção `itens` - inventario (RF003).
/// Campos (>= 5): uid, personagemId, nome, nomeBusca, tipo, quantidade, peso, criadoEm.
class Item {
  final String id;
  final String uid;
  final String personagemId; // a qual personagem o item pertence
  final String nome;
  final String tipo; // Arma, Armadura, Pocao, Misc...
  final int quantidade;
  final double peso;

  Item({
    required this.id,
    required this.uid,
    required this.personagemId,
    required this.nome,
    required this.tipo,
    this.quantidade = 1,
    this.peso = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'personagemId': personagemId,
      'nome': nome,
      'nomeBusca': nome.toLowerCase(),
      'tipo': tipo,
      'quantidade': quantidade,
      'peso': peso,
      'criadoEm': FieldValue.serverTimestamp(),
    };
  }

  factory Item.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Item(
      id: doc.id,
      uid: data['uid'] ?? '',
      personagemId: data['personagemId'] ?? '',
      nome: data['nome'] ?? '',
      tipo: data['tipo'] ?? '',
      quantidade: (data['quantidade'] ?? 1) as int,
      peso: (data['peso'] ?? 0).toDouble(),
    );
  }
}
