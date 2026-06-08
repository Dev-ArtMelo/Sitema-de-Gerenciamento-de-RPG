// lib/models/note.dart
import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo da coleção `anotacoes` - notas de campanha (RF003).
/// Campos (>= 5): uid, titulo, tituloBusca, conteudo, categoria, criadoEm.
class Note {
  final String id;
  final String uid;
  final String titulo;
  final String conteudo;
  final String categoria; // Missao, NPC, Local, Geral...
  final DateTime? criadoEm;

  Note({
    required this.id,
    required this.uid,
    required this.titulo,
    required this.conteudo,
    required this.categoria,
    this.criadoEm,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'titulo': titulo,
      'tituloBusca': titulo.toLowerCase(),
      'conteudo': conteudo,
      'categoria': categoria,
      'criadoEm': FieldValue.serverTimestamp(),
    };
  }

  factory Note.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Note(
      id: doc.id,
      uid: data['uid'] ?? '',
      titulo: data['titulo'] ?? '',
      conteudo: data['conteudo'] ?? '',
      categoria: data['categoria'] ?? 'Geral',
      criadoEm: (data['criadoEm'] as Timestamp?)?.toDate(),
    );
  }
}
