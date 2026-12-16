import 'package:flutter/material.dart';

class InterventionScreen extends StatelessWidget {
  const InterventionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String ticketId = ModalRoute.of(context)!.settings.arguments as String;
    return Scaffold(
      appBar: AppBar(title: Text('Interventions $ticketId')),
      body: const Center(child: Text('Écran Interventions & Historique (Membre 5)')),
    );
  }
}