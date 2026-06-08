// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/character.dart';
import '../models/item.dart';
import '../models/dice_roll.dart';
import '../models/note.dart';

/// Centraliza o acesso ao Firestore para as 4 colecoes do app:
/// personagens, itens, rolagens e anotacoes.
/// Todos os dados sao isolados por usuario (campo `uid`) - RF003.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference get _personagens => _db.collection('personagens');
  CollectionReference get _itens => _db.collection('itens');
  CollectionReference get _rolagens => _db.collection('rolagens');
  CollectionReference get _anotacoes => _db.collection('anotacoes');

  // ============ PERSONAGENS ============

  /// RF005 - Stream em tempo real dos personagens do usuario logado.
  Stream<List<Character>> streamPersonagens() {
    return _personagens
        .where('uid', isEqualTo: _uid)
        .orderBy('criadoEm', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Character.fromDoc(d)).toList());
  }

  /// RF003 - Inserir personagem.
  Future<void> addPersonagem(Character c) {
    return _personagens.add(c.toMap());
  }

  /// RF004 - Atualizar personagem.
  Future<void> updatePersonagem(String id, Character c) {
    return _personagens.doc(id).update(c.toMap());
  }

  Future<void> deletePersonagem(String id) {
    return _personagens.doc(id).delete();
  }

  // ============ ITENS (inventario) ============

  /// RF005 - Stream dos itens de um personagem (segunda colecao em tempo real).
  Stream<List<Item>> streamItens(String personagemId) {
    return _itens
        .where('uid', isEqualTo: _uid)
        .where('personagemId', isEqualTo: personagemId)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Item.fromDoc(d)).toList());
  }

  /// RF003 - Inserir item.
  Future<void> addItem(Item i) {
    return _itens.add(i.toMap());
  }

  /// RF004 - Atualizar item (segunda colecao para atualizacao).
  Future<void> updateItem(String id, Item i) {
    return _itens.doc(id).update(i.toMap());
  }

  Future<void> deleteItem(String id) {
    return _itens.doc(id).delete();
  }

  // ============ ROLAGENS (dados) ============

  /// RF003 - Salvar uma rolagem de dados.
  Future<void> addRolagem(DiceRoll r) {
    return _rolagens.add(r.toMap());
  }

  /// Historico de rolagens em tempo real.
  Stream<List<DiceRoll>> streamRolagens() {
    return _rolagens
        .where('uid', isEqualTo: _uid)
        .orderBy('dataHora', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs.map((d) => DiceRoll.fromDoc(d)).toList());
  }

  // ============ ANOTACOES ============

  /// RF003 - Inserir anotacao.
  Future<void> addNote(Note n) {
    return _anotacoes.add(n.toMap());
  }

  Stream<List<Note>> streamNotes() {
    return _anotacoes
        .where('uid', isEqualTo: _uid)
        .orderBy('criadoEm', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Note.fromDoc(d)).toList());
  }

  Future<void> updateNote(String id, Note n) {
    return _anotacoes.doc(id).update(n.toMap());
  }

  Future<void> deleteNote(String id) {
    return _anotacoes.doc(id).delete();
  }

  // ============ PESQUISA (RF006) ============

  /// RF006 - Pesquisa case-insensitive de personagens pelo campo `nomeBusca`.
  /// `ordenarPor`: 'nome' (alfabetica) ou 'nivel'.
  /// `descendente`: inverte a ordenacao.
  /// Usa range query no campo lowercase: a pesquisa nao diferencia maiusculas.
  Future<List<Character>> pesquisarPersonagens(
    String termo, {
    String ordenarPor = 'nome',
    bool descendente = false,
  }) async {
    final t = termo.toLowerCase().trim();

    Query query = _personagens.where('uid', isEqualTo: _uid);

    if (t.isNotEmpty) {
      // Range query: tudo que comeca com o termo digitado.
      query = query
          .where('nomeBusca', isGreaterThanOrEqualTo: t)
          .where('nomeBusca', isLessThanOrEqualTo: '$t\uf8ff')
          .orderBy('nomeBusca');
    } else {
      // Sem termo: lista tudo, ordenado pelo criterio escolhido.
      final campo = ordenarPor == 'nivel' ? 'nivel' : 'nomeBusca';
      query = query.orderBy(campo, descending: descendente);
    }

    final snap = await query.get();
    var lista = snap.docs.map((d) => Character.fromDoc(d)).toList();

    // Quando ha termo, aplica a ordenacao escolhida em memoria
    // (o Firestore exige orderBy('nomeBusca') junto da range query).
    if (t.isNotEmpty) {
      if (ordenarPor == 'nivel') {
        lista.sort((a, b) => a.level.compareTo(b.level));
      } else {
        lista.sort((a, b) =>
            a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      }
      if (descendente) {
        lista = lista.reversed.toList();
      }
    }

    return lista;
  }
}
