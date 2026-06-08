// lib/models/character.dart
import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo da coleção `personagens` (RF003).
/// Campos (>= 5): uid, nome, nomeBusca, classe, nivel, hp, mana, criadoEm.
class Character {
  final String id;
  final String uid; // dono do registro (isolamento por usuario)
  final String name;
  final String charClass;
  final int level;
  final int hp;
  final int mana;

  Character({
    required this.id,
    required this.uid,
    required this.name,
    required this.charClass,
    this.level = 1,
    this.hp = 10,
    this.mana = 0,
  });

  /// Converte para o formato salvo no Firestore.
  /// `nomeBusca` guarda o nome em minusculas para pesquisa case-insensitive (RF006).
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nome': name,
      'nomeBusca': name.toLowerCase(),
      'classe': charClass,
      'nivel': level,
      'hp': hp,
      'mana': mana,
      'criadoEm': FieldValue.serverTimestamp(),
    };
  }

  /// Cria um Character a partir de um documento do Firestore.
  factory Character.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Character(
      id: doc.id,
      uid: data['uid'] ?? '',
      name: data['nome'] ?? '',
      charClass: data['classe'] ?? '',
      level: (data['nivel'] ?? 1) as int,
      hp: (data['hp'] ?? 10) as int,
      mana: (data['mana'] ?? 0) as int,
    );
  }
}
