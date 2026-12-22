import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ticket.dart';
import '../providers/helpdesk_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

class TicketDetailScreen extends StatefulWidget {
  const TicketDetailScreen({super.key});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  String? _selectedId;

  String _date(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} à ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final ticketId = ModalRoute.of(context)!.settings.arguments as String;
    final provider = context.watch<HelpdeskProvider>();
    final ticket = provider.getTicketById(ticketId);

    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Ticket introuvable.')),
      );
    }

    final closed = ticket.status == TicketStatus.cloture;
    final technician = provider.getTechnicianById(ticket.technicianId);
    final assigned = ticket.technicianId != null;
    final selected = _selectedId ?? ticket.technicianId;
    final closedAt = ticket.closedAt;

    return Scaffold(
      appBar: AppBar(
        title: Text(ticket.id),
        actions: [
          if (!closed)
            IconButton(
              tooltip: 'Modifier le ticket',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.pushNamed(context, '/ticket-form',
                  arguments: ticket.id),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card([
            Row(
              children: [
                PriorityBadge(priority: ticket.priority),
                const Spacer(),
                StatusBadge(status: ticket.status),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              ticket.subject,
              style: const TextStyle(
                fontSize: 20,
                height: 1.25,
                letterSpacing: -0.3,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            if (ticket.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                ticket.description,
                style: const TextStyle(
                    fontSize: 14, height: 1.5, color: AppTheme.textMuted),
              ),
            ],
            const Divider(height: 28),
            _steps(ticket.status),
          ]),
          _title('Informations'),
          _card([
            _info(Icons.person_outline_rounded, 'Demandeur', ticket.requester),
            _info(Icons.category_outlined, 'Catégorie', ticket.category.label),
            _info(Icons.calendar_today_outlined, 'Créé le',
                _date(ticket.createdAt)),
            if (closedAt != null) ...[
              _info(Icons.event_available_outlined, 'Clôturé le',
                  _date(closedAt)),
              _info(Icons.timer_outlined, 'Délai de résolution',
                  provider.getResolutionDuration(ticket)),
            ],
          ]),
          _title('Technicien'),
          _card([
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                  foregroundColor: AppTheme.primary,
                  child: technician == null
                      ? const Icon(Icons.person_add_alt_rounded, size: 20)
                      : Text(technician.name.characters.first.toUpperCase()),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    technician?.name ?? 'Aucun technicien affecté',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
              ],
            ),
            if (!closed) ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                key: ValueKey(ticket.technicianId),
                initialValue: ticket.technicianId,
                isExpanded: true,
                decoration: const InputDecoration(
                    hintText: 'Choisir un technicien'),
                items: [
                  for (final t in provider.technicians)
                    DropdownMenuItem(value: t.id, child: Text(t.name)),
                ],
                onChanged: (id) => setState(() => _selectedId = id),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: selected == null || selected == ticket.technicianId
                      ? null
                      : () {
                          final error =
                              provider.assignTechnician(ticket.id, selected);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(error ?? 'Technicien affecté')),
                          );
                        },
                  child: Text(assigned
                      ? 'Réaffecter le technicien'
                      : 'Affecter le technicien'),
                ),
              ),
            ],
          ]),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.history_rounded, size: 18),
            label: Text(assigned
                ? 'Voir les interventions'
                : 'Affectez d’abord un technicien'),
            onPressed: assigned
                ? () => Navigator.pushNamed(context, '/interventions',
                    arguments: ticket.id)
                : null,
          ),
        ),
      ),
    );
  }

  // Cycle de vie : Ouvert → Affecté → En cours → Clôturé
  Widget _steps(TicketStatus current) {
    const steps = TicketStatus.values;
    final reached = steps.indexOf(current);
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i <= reached ? AppTheme.primary : AppTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  steps[i].label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        i == reached ? FontWeight.w700 : FontWeight.w500,
                    color: i == reached
                        ? AppTheme.textDark
                        : AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppTheme.textDark,
          ),
        ),
      );

  Widget _card(List<Widget> children) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      );

  Widget _info(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppTheme.textMuted),
            const SizedBox(width: 10),
            Text(label,
                style:
                    const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
            ),
          ],
        ),
      );
}