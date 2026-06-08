// lib/screens/about_screen.dart
import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre o Projeto')),
      body: const Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gerenciador de RPG',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text('Objetivo:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(
                'Aplicativo para gerenciar fichas de personagens de RPG de mesa, '
                'inventario, anotacoes de campanha e rolagem de dados. '
                'Integrado ao Firebase (Auth + Firestore) e consumindo a D&D 5e API.'),
            SizedBox(height: 24),
            Text('Equipe de Desenvolvimento:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('- Arthur Santos Melo (RA 831540)'),
            Text('- Gabriel Luis dos Santos Justino (RA 838858)'),
            Text('- Hugo Alves Barbosa de Freitas (RA 840239)'),
            SizedBox(height: 24),
            Text('Instituicao / Disciplina:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('UNAERP / Mobile II'),
            Spacer(),
            Center(
                child: Text('Versao 1.0.0',
                    style: TextStyle(color: Colors.grey))),
          ],
        ),
      ),
    );
  }
}
