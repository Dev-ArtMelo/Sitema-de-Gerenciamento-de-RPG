// lib/firebase_options.dart
//
// ============================================================================
// ATENCAO: ESTE E UM ARQUIVO PLACEHOLDER / TEMPORARIO!
// ============================================================================
//
// Voce DEVE substitui-lo pelo arquivo real gerado automaticamente
// pelo comando (rode na raiz do projeto, depois de configurar o Firebase):
//
//     flutterfire configure
//
// Esse comando cria este mesmo arquivo com as chaves reais do SEU projeto
// Firebase. Sem isso, o app NAO vai conectar ao Firebase.
//
// O passo a passo completo esta no arquivo PASSO_A_PASSO_FIREBASE.md.
// ============================================================================

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  // VALORES DE EXEMPLO - SUBSTITUA rodando `flutterfire configure`.

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCipUWv4ZQOcVRrDYCWwlZCDE11IGwxRsQ',
    appId: '1:70222108163:web:05df1b5c33bf452a8c6036',
    messagingSenderId: '70222108163',
    projectId: 'rpg-manager-unaerp',
    authDomain: 'rpg-manager-unaerp.firebaseapp.com',
    storageBucket: 'rpg-manager-unaerp.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDbfUbWICDsHNEAaCczCTASICL5yeO4hEY',
    appId: '1:70222108163:android:7faef31c9401e08d8c6036',
    messagingSenderId: '70222108163',
    projectId: 'rpg-manager-unaerp',
    storageBucket: 'rpg-manager-unaerp.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCyrWWBr5uZ06QlY0SB9nQDZPj7Cp6L6C4',
    appId: '1:70222108163:ios:706bdcc1589a1d2d8c6036',
    messagingSenderId: '70222108163',
    projectId: 'rpg-manager-unaerp',
    storageBucket: 'rpg-manager-unaerp.firebasestorage.app',
    iosBundleId: 'com.example.rpgManager',
  );
}
