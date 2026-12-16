import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HelpDesk - Accueil')),
      body: const Center(child: Text('Écran Accueil (Membre 2)')),
    );
  }
}