import 'package:flutter/material.dart';
import '../models/ticket.dart';

class StatusBadge extends StatelessWidget {
  final TicketStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case TicketStatus.ouvert:
        bgColor = Colors.blue.shade100;
        textColor = Colors.blue.shade900;
        break;
      case TicketStatus.affecte:
        bgColor = Colors.purple.shade100;
        textColor = Colors.purple.shade900;
        break;
      case TicketStatus.enCours:
        bgColor = Colors.orange.shade100;
        textColor = Colors.orange.shade900;
        break;
      case TicketStatus.cloture:
        bgColor = Colors.green.shade100;
        textColor = Colors.green.shade900;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}