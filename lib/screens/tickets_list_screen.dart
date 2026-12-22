import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ticket.dart';
import '../providers/helpdesk_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ticket_card.dart';

class TicketsListScreen extends StatefulWidget {
  const TicketsListScreen({super.key});

  @override
  State<TicketsListScreen> createState() => _TicketsListScreenState();
}

class _TicketsListScreenState extends State<TicketsListScreen> {
  // null = "Tous" (pas de filtre sur ce critère)
  TicketStatus? _status;
  TicketPriority? _priority;
  TicketCategory? _category;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Si l'accueil envoie un statut en arguments, on pré-filtre (une seule fois)
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is TicketStatus) _status = args;
      _initialized = true;
    }
  }

  void _resetFilters() {
    setState(() {
      _status = null;
      _priority = null;
      _category = null;
    });
  }

  // Une ligne de puces de filtre, réutilisée pour les 3 critères
  Widget _filterRow<T>({
    required String title,
    required List<T> values,
    required T? selected,
    required String Function(T) label,
    required void Function(T?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(title,
                style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Tous'),
                      selected: selected == null,
                      onSelected: (_) => onChanged(null),
                    ),
                  ),
                  for (final v in values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(label(v)),
                        selected: selected == v,
                        onSelected: (_) => onChanged(v),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch : la liste se met à jour quand un ticket est créé/modifié
    final all = context.watch<HelpdeskProvider>().allTickets;

    final tickets = all.where((t) {
      return (_status == null || t.status == _status) &&
          (_priority == null || t.priority == _priority) &&
          (_category == null || t.category == _category);
    }).toList();

    final hasFilter = _status != null || _priority != null || _category != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Liste des tickets')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                _filterRow<TicketStatus>(
                  title: 'Statut',
                  values: TicketStatus.values,
                  selected: _status,
                  label: (s) => s.label,
                  onChanged: (v) => setState(() => _status = v),
                ),
                _filterRow<TicketPriority>(
                  title: 'Priorité',
                  values: TicketPriority.values,
                  selected: _priority,
                  label: (p) => p.label,
                  onChanged: (v) => setState(() => _priority = v),
                ),
                _filterRow<TicketCategory>(
                  title: 'Catégorie',
                  values: TicketCategory.values,
                  selected: _category,
                  label: (c) => c.label,
                  onChanged: (v) => setState(() => _category = v),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('${tickets.length} ticket(s)',
                    style: const TextStyle(color: AppTheme.textMuted)),
                const Spacer(),
                if (hasFilter)
                  TextButton(
                    onPressed: _resetFilters,
                    child: const Text('Réinitialiser'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: tickets.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off,
                            size: 48, color: AppTheme.textMuted),
                        const SizedBox(height: 8),
                        const Text('Aucun ticket trouvé',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                        if (hasFilter)
                          TextButton(
                            onPressed: _resetFilters,
                            child: const Text('Effacer les filtres'),
                          ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: tickets.length,
                    itemBuilder: (context, i) {
                      final t = tickets[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TicketCard(
                          ticket: t,
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/ticket-detail',
                            arguments: t.id,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}