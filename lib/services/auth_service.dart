// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Centraliza autenticacao (RF001) e registro (RF002).
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Stream do estado de login - usado pelo AuthGate no main.dart.
  Stream<User?> get authState => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// RF001 - Login com e-mail e senha.
  Future<UserCredential> signIn(String email, String senha) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
  }

  /// RF002 - Registro. Cria a conta no Auth e grava o perfil
  /// (com 3 campos adicionais) na coleção `usuarios` do Firestore.
  Future<UserCredential> register({
    required String nome,
    required String email,
    required String telefone,
    required String senha,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );

    await _db.collection('usuarios').doc(cred.user!.uid).set({
      'uid': cred.user!.uid,
      'nome': nome,
      'email': email.trim(),
      'telefone': telefone,
      'criadoEm': FieldValue.serverTimestamp(),
    });

    // Define o nome de exibicao no proprio perfil do Auth.
    await cred.user!.updateDisplayName(nome);
    return cred;
  }

  /// RF001 - Recuperação de senha REAL (envia e-mail de redefinicao).
  Future<void> resetPassword(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() => _auth.signOut();

  /// Validacao de senha forte (RF002):
  /// mínimo 8 caracteres, 1 maiuscula, 1 minuscula, 1 numero e 1 caractere especial.
  /// Retorna null se valida, ou a mensagem de erro.
  static String? validarSenhaForte(String? valor) {
    final senha = valor ?? '';
    if (senha.length < 8) {
      return 'A senha deve ter pelo menos 8 caracteres.';
    }
    if (!RegExp(r'[A-Z]').hasMatch(senha)) {
      return 'A senha deve conter ao menos uma letra maiuscula.';
    }
    if (!RegExp(r'[a-z]').hasMatch(senha)) {
      return 'A senha deve conter ao menos uma letra minuscula.';
    }
    if (!RegExp(r'[0-9]').hasMatch(senha)) {
      return 'A senha deve conter ao menos um numero.';
    }
    if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(senha)) {
      return 'A senha deve conter ao menos um caractere especial.';
    }
    return null;
  }

  /// Traduz os codigos de erro do Firebase para mensagens amigaveis.
  static String mensagemErro(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'E-mail invalido.';
        case 'user-disabled':
          return 'Esta conta foi desativada.';
        case 'user-not-found':
          return 'Usuario nao encontrado.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'E-mail ou senha incorretos.';
        case 'email-already-in-use':
          return 'Este e-mail ja esta cadastrado.';
        case 'weak-password':
          return 'A senha e muito fraca.';
        case 'too-many-requests':
          return 'Muitas tentativas. Tente novamente mais tarde.';
        default:
          return 'Erro: ${e.message ?? e.code}';
      }
    }
    return 'Ocorreu um erro inesperado.';
  }
}
