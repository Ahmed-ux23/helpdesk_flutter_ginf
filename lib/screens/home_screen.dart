import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ticket.dart';
import '../providers/helpdesk_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HelpdeskProvider>();
    final total = provider.allTickets.length;
    final closed = provider.closedCount;
    final resolutionRate = total == 0 ? 0.0 : closed / total;

    final activeTickets = provider.openAndActiveTickets.take(3).toList();
    final closedTickets = provider.closedTickets.take(2).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text('HelpDesk ENIAD'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Liste des tickets',
            icon: const Icon(Icons.list_alt_rounded, color: AppTheme.textMuted),
            onPressed: () => Navigator.pushNamed(context, '/tickets'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bannière Hero avec taux de résolution
            _HeroSummaryCard(
              totalTickets: total,
              closedTickets: closed,
              resolutionRate: resolutionRate,
            ),
            const SizedBox(height: 16),

            // 3 cartes KPI
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Ouverts',
                    count: provider.openCount,
                    color: AppTheme.statusOpen,
                    icon: Icons.inbox_rounded,
                    onTap: () => Navigator.pushNamed(context, '/tickets'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    title: 'En cours',
                    count: provider.inProgressCount,
                    color: AppTheme.statusInProgress,
                    icon: Icons.engineering_rounded,
                    onTap: () => Navigator.pushNamed(context, '/tickets'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    title: 'Clôturés',
                    count: provider.closedCount,
                    color: AppTheme.statusClosed,
                    icon: Icons.task_alt_rounded,
                    onTap: () => Navigator.pushNamed(context, '/tickets'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Boutons d'action principaux
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/ticket-form'),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('Nouveau ticket'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/tickets'),
                    icon: const Icon(Icons.format_list_bulleted_rounded, size: 18),
                    label: const Text('Voir la liste'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Tickets actifs
            _SectionHeader(
              title: 'Tickets actifs',
              count: provider.openAndActiveTickets.length,
              onSeeAll: () => Navigator.pushNamed(context, '/tickets'),
            ),
            const SizedBox(height: 10),
            if (activeTickets.isEmpty)
              const _EmptyCard(message: 'Aucun ticket actif pour le moment.')
            else
              ...activeTickets.map(
                (ticket) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _TicketRowCard(
                    ticket: ticket,
                    footerText: '${ticket.requester} • ${ticket.category.label}',
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Récemment clôturés
            _SectionHeader(
              title: 'Récemment clôturés',
              count: provider.closedCount,
              onSeeAll: () => Navigator.pushNamed(context, '/tickets'),
            ),
            const SizedBox(height: 10),
            if (closedTickets.isEmpty)
              const _EmptyCard(message: 'Aucun ticket clôturé.')
            else
              ...closedTickets.map(
                (ticket) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _TicketRowCard(
                    ticket: ticket,
                    footerText:
                        'Résolu en ${provider.getResolutionDuration(ticket)}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  final int totalTickets;
  final int closedTickets;
  final double resolutionRate;

  const _HeroSummaryCard({
    required this.totalTickets,
    required this.closedTickets,
    required this.resolutionRate,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (resolutionRate * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Vue d’ensemble',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$totalTickets tickets',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$closedTickets résolus sur $totalTickets demandes enregistrées',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Taux de résolution',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$percent %',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: resolutionRate,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.22),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _StatCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(height: 12),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final VoidCallback onSeeAll;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textDark,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppTheme.border,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
            ),
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onSeeAll,
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primary,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: const Text('Tout voir'),
        ),
      ],
    );
  }
}

class _TicketRowCard extends StatelessWidget {
  final Ticket ticket;
  final String footerText;

  const _TicketRowCard({
    required this.ticket,
    required this.footerText,
  });

  IconData _categoryIcon(TicketCategory category) {
    switch (category) {
      case TicketCategory.reseau:
        return Icons.wifi_rounded;
      case TicketCategory.materiel:
        return Icons.computer_rounded;
      case TicketCategory.logiciel:
        return Icons.apps_rounded;
      case TicketCategory.acces:
        return Icons.lock_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.pushNamed(
          context,
          '/ticket-detail',
          arguments: ticket.id,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    ticket.id,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  PriorityBadge(priority: ticket.priority),
                  const Spacer(),
                  StatusBadge(status: ticket.status),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ticket.subject,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    _categoryIcon(ticket.category),
                    size: 14,
                    color: AppTheme.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      footerText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppTheme.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String message;

  const _EmptyCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Text(
            message,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
        ),
      ),
    );
  }
}