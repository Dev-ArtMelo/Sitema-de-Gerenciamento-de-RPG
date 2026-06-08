// lib/models/dice_roll.dart
import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo da coleção `rolagens` - historico de dados (RF003).
/// Campos (>= 5): uid, tipoDado, quantidade, resultados, total, dataHora.
class DiceRoll {
  final String id;
  final String uid;
  final int tipoDado; // 4, 6, 8, 10, 12, 20, 100
  final int quantidade;
  final List<int> resultados;
  final int total;
  final DateTime? dataHora;

  DiceRoll({
    required this.id,
    required this.uid,
    required this.tipoDado,
    required this.quantidade,
    required this.resultados,
    required this.total,
    this.dataHora,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'tipoDado': tipoDado,
      'quantidade': quantidade,
      'resultados': resultados,
      'total': total,
      'dataHora': FieldValue.serverTimestamp(),
    };
  }

  factory DiceRoll.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DiceRoll(
      id: doc.id,
      uid: data['uid'] ?? '',
      tipoDado: (data['tipoDado'] ?? 20) as int,
      quantidade: (data['quantidade'] ?? 1) as int,
      resultados: List<int>.from(data['resultados'] ?? const []),
      total: (data['total'] ?? 0) as int,
      dataHora: (data['dataHora'] as Timestamp?)?.toDate(),
    );
  }
}
