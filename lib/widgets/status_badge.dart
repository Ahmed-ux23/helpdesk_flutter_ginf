import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final TicketStatus status;

  const StatusBadge({super.key, required this.status});

  Color _getColor() {
    switch (status) {
      case TicketStatus.ouvert:
        return AppTheme.statusOpen;
      case TicketStatus.affecte:
        return AppTheme.statusAssigned;
      case TicketStatus.enCours:
        return AppTheme.statusInProgress;
      case TicketStatus.cloture:
        return AppTheme.statusClosed;
    }
  }

  IconData _getIcon() {
    switch (status) {
      case TicketStatus.ouvert:
        return Icons.fiber_new_rounded;
      case TicketStatus.affecte:
        return Icons.person_outline_rounded;
      case TicketStatus.enCours:
        return Icons.build_circle_outlined;
      case TicketStatus.cloture:
        return Icons.check_circle_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getIcon(), size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class PriorityBadge extends StatelessWidget {
  final TicketPriority priority;

  const PriorityBadge({super.key, required this.priority});

  Color _getColor() {
    switch (priority) {
      case TicketPriority.basse:
        return Colors.blueGrey;
      case TicketPriority.moyenne:
        return Colors.amber.shade800;
      case TicketPriority.haute:
        return Colors.deepOrange;
      case TicketPriority.critique:
        return Colors.red.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        priority.label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}