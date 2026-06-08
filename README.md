# RPG Manager (Gerenciador de RPG)

Aplicativo Flutter + Firebase para gerenciamento de fichas de RPG de mesa,
desenvolvido como Projeto Pratico da disciplina Mobile II.

## Equipe
- Arthur Santos Melo (RA 831540)
- Gabriel Luis dos Santos Justino (RA 838858)
- Hugo Alves Barbosa de Freitas (RA 840239)

## Stack
- Flutter SDK
- Firebase Authentication (login/registro/recuperacao reais)
- Cloud Firestore (4 colecoes: personagens, itens, rolagens, anotacoes)
- D&D 5e API (consumo de API REST publica)
- Firebase Hosting (publicacao web)

## Requisitos atendidos
| RF | Descricao | Onde |
|----|-----------|------|
| RF001 | Autenticacao + recuperacao de senha | `auth_service.dart`, `login_screen.dart`, `forgot_password_screen.dart` |
| RF002 | Registro + perfil + senha forte | `auth_service.dart`, `register_screen.dart` |
| RF003 | Insercao em 4 colecoes | `firestore_service.dart`, telas de add |
| RF004 | Atualizacao (personagens, itens, notas) | `edit_character_screen.dart`, dialogs |
| RF005 | Recuperacao em tempo real (StreamBuilder + ListView) | `home_screen.dart`, `character_detail_screen.dart` |
| RF006 | Pesquisa case-insensitive com ordenacao | `search_screen.dart` |
| RF007 | Consumo de API REST | `api_service.dart`, `spells_api_screen.dart` |

## Como rodar
Veja o arquivo **PASSO_A_PASSO_FIREBASE.md** para o guia completo de instalacao,
configuracao do Firebase e publicacao no Hosting.

Resumo rapido:
```bash
flutter pub get
flutterfire configure      # gera lib/firebase_options.dart com as chaves reais
flutter run -d chrome
```
