import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/intervention.dart';
import '../models/ticket.dart';
import '../providers/helpdesk_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

class InterventionScreen extends StatefulWidget {
  const InterventionScreen({super.key});

  @override
  State<InterventionScreen> createState() => _InterventionScreenState();
}

class _InterventionScreenState extends State<InterventionScreen> {
  final TextEditingController _interventionController = TextEditingController();
  final TextEditingController _resolutionController = TextEditingController();
  final GlobalKey<FormState> _interventionFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _closeFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _interventionController.dispose();
    _resolutionController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/$year à $hour:$minute';
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : AppTheme.statusClosed,
      ),
    );
  }

  void _handleAddIntervention(HelpdeskProvider provider, Ticket ticket) {
    if (!_interventionFormKey.currentState!.validate()) return;

    final error = provider.addIntervention(
      ticket.id,
      _interventionController.text,
    );

    if (error != null) {
      _showSnackBar(error, isError: true);
      return;
    }

    _interventionController.clear();
    _showSnackBar('Intervention horodatée ajoutée.');
  }

  Future<void> _handleCloseTicket(
    HelpdeskProvider provider,
    Ticket ticket,
  ) async {
    if (!_closeFormKey.currentState!.validate()) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmer la clôture'),
        content: const Text(
          'Voulez-vous vraiment clôturer ce ticket avec ce commentaire de résolution ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clôturer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final error = provider.closeTicket(
      ticket.id,
      _resolutionController.text,
    );

    if (error != null) {
      _showSnackBar(error, isError: true);
      return;
    }

    _resolutionController.clear();
    _showSnackBar('Ticket clôturé avec succès.');
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is! String || args.trim().isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Interventions')),
        body: const Center(
          child: Text('Identifiant de ticket manquant ou invalide.'),
        ),
      );
    }

    final String ticketId = args;
    final provider = context.watch<HelpdeskProvider>();
    final ticket = provider.getTicketById(ticketId);

    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Interventions $ticketId')),
        body: Center(child: Text('Ticket introuvable ($ticketId).')),
      );
    }

    final technician = provider.getTechnicianById(ticket.technicianId);
    final bool hasTechnician = ticket.technicianId != null;
    final bool isClosed = ticket.status == TicketStatus.cloture;

    // Historique chronologique (du plus ancien au plus récent)
    final interventions =
        provider.getInterventionsForTicket(ticket.id).reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Interventions • ${ticket.id}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTicketSummaryCard(context, ticket, technician?.name, provider),
          const SizedBox(height: 16),
          if (!hasTechnician && !isClosed)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.statusAssigned.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.statusAssigned),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: AppTheme.textDark),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Aucun technicien affecté : l’ajout d’intervention et la clôture sont bloqués.',
                      style: TextStyle(
                        color: AppTheme.textDark,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (!isClosed) ...[
            _buildAddInterventionCard(
              context,
              provider,
              ticket,
              canAddIntervention: hasTechnician,
            ),
            const SizedBox(height: 16),
          ],
          _buildHistorySection(context, interventions),
          const SizedBox(height: 16),
          if (!isClosed)
            _buildCloseTicketCard(
              context,
              provider,
              ticket,
              canClose: hasTechnician,
            ),
        ],
      ),
    );
  }

  Widget _buildTicketSummaryCard(
    BuildContext context,
    Ticket ticket,
    String? technicianName,
    HelpdeskProvider provider,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ticket.subject,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                StatusBadge(status: ticket.status),
              ],
            ),
            const SizedBox(height: 8),
            Text('Technicien : ${technicianName ?? "Non affecté"}'),
            Text('Priorité : ${ticket.priority.label} • Catégorie : ${ticket.category.label}'),
            Text('Créé le : ${_formatDateTime(ticket.createdAt)}'),
            if (ticket.closedAt != null) ...[
              Text('Clôturé le : ${_formatDateTime(ticket.closedAt!)}'),
              Text('Durée : ${provider.getResolutionDuration(ticket)}'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAddInterventionCard(
    BuildContext context,
    HelpdeskProvider provider,
    Ticket ticket, {
    required bool canAddIntervention,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Form(
          key: _interventionFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nouvelle intervention horodatée',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _interventionController,
                enabled: canAddIntervention,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Compte rendu / action effectuée',
                  hintText: 'Ex. Redémarrage du routeur, vérification des droits...',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir un commentaire d’intervention.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: canAddIntervention
                      ? () => _handleAddIntervention(provider, ticket)
                      : null,
                  icon: const Icon(Icons.add_comment_outlined),
                  label: const Text('Ajouter l’intervention'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistorySection(
    BuildContext context,
    List<Intervention> interventions,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Historique chronologique (${interventions.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 10),
            if (interventions.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Aucune intervention enregistrée pour ce ticket.'),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: interventions.length,
                separatorBuilder: (_, __) => const Divider(height: 16),
                itemBuilder: (context, index) {
                  final item = interventions[index];
                  final isClosure = item.comment.startsWith('[CLÔTURE]');
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      child: Icon(
                        isClosure
                            ? Icons.check_circle_outline
                            : Icons.build_outlined,
                        size: 20,
                      ),
                    ),
                    title: Text(item.comment),
                    subtitle: Text(
                      '${item.id} • ${_formatDateTime(item.date)}',
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCloseTicketCard(
    BuildContext context,
    HelpdeskProvider provider,
    Ticket ticket, {
    required bool canClose,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Form(
          key: _closeFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Clôturer le ticket',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _resolutionController,
                enabled: canClose,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Commentaire de résolution (obligatoire)',
                  hintText: 'Décrivez la solution finale appliquée...',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Un commentaire de résolution est obligatoire.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: canClose
                      ? () => _handleCloseTicket(provider, ticket)
                      : null,
                  icon: const Icon(Icons.task_alt),
                  label: const Text('Clôturer le ticket'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}