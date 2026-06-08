// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../models/character.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'add_character_screen.dart';
import 'character_detail_screen.dart';
import 'roll_dice_screen.dart';
import 'about_screen.dart';
import 'search_screen.dart';
import 'notes_screen.dart';
import 'spells_api_screen.dart';

/// RF005 - Lista os personagens do usuario em tempo real (StreamBuilder + ListView).
class HomeScreen extends StatelessWidget {
  final VoidCallback? onToggleTheme;
  const HomeScreen({super.key, this.onToggleTheme});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Personagens'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Pesquisar',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.casino),
            tooltip: 'Rolar Dados',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const RollDiceScreen())),
          ),
          if (onToggleTheme != null)
            IconButton(
              icon: const Icon(Icons.brightness_6),
              tooltip: 'Alternar tema',
              onPressed: onToggleTheme,
            ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'notas':
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const NotesScreen()));
                  break;
                case 'magias':
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SpellsApiScreen()));
                  break;
                case 'sobre':
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AboutScreen()));
                  break;
                case 'sair':
                  AuthService().signOut();
                  break;
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'notas', child: Text('Anotacoes')),
              PopupMenuItem(value: 'magias', child: Text('Catalogo de Magias (API)')),
              PopupMenuItem(value: 'sobre', child: Text('Sobre')),
              PopupMenuItem(value: 'sair', child: Text('Sair')),
            ],
          ),
        ],
      ),
      body: StreamBuilder<List<Character>>(
        stream: fs.streamPersonagens(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    const Text('Erro ao carregar os personagens.'),
                    const SizedBox(height: 4),
                    Text('${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            );
          }

          final characters = snapshot.data ?? [];
          if (characters.isEmpty) {
            return const Center(
              child: Text('Nenhum personagem cadastrado.\nToque em + para criar.',
                  textAlign: TextAlign.center),
            );
          }

          return ListView.builder(
            itemCount: characters.length,
            itemBuilder: (context, index) {
              final char = characters[index];
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.deepPurple,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(char.name),
                subtitle: Text(
                    'Classe: ${char.charClass} | Nivel: ${char.level}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CharacterDetailScreen(character: char),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddCharacterScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
