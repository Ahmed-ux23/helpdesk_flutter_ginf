import 'package:flutter/material.dart';

class TicketsListScreen extends StatelessWidget {
  const TicketsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Liste des Tickets')),
      body: const Center(child: Text('Écran Liste & Filtres (Membre 3)')),
    );
  }
}