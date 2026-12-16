import 'package:flutter/material.dart';

class TicketFormScreen extends StatelessWidget {
  const TicketFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String? ticketId = ModalRoute.of(context)?.settings.arguments as String?;
    return Scaffold(
      appBar: AppBar(title: Text(ticketId == null ? 'Nouveau Ticket' : 'Modifier Ticket')),
      body: const Center(child: Text('Écran Formulaire (Membre 4)')),
    );
  }
}