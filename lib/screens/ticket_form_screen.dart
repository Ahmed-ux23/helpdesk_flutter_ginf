import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/ticket.dart';
import '../providers/helpdesk_provider.dart';
import '../widgets/app_header.dart';
import '../widgets/app_form_card.dart';
import '../widgets/app_section_title.dart';

class TicketFormScreen extends StatefulWidget { 
  const TicketFormScreen({super.key});

  @override
  State<TicketFormScreen> createState() =>
      _TicketFormScreenState();
}

class _TicketFormScreenState extends State<TicketFormScreen> {
  
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _requesterController =
      TextEditingController();

  final TextEditingController _subjectController =
      TextEditingController();

  final TextEditingController _descriptionController =
      TextEditingController();

  TicketCategory? _selectedCategory;
  TicketPriority? _selectedPriority;

  String? _ticketId;
  bool _initialized = false;
  bool _ticketNotFound = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;
    _initialized = true;

    _ticketId =
        ModalRoute.of(context)?.settings.arguments as String?;

    if (_ticketId != null) {
      final provider = context.read<HelpdeskProvider>();
      final ticket = provider.getTicketById(_ticketId!);

      if (ticket != null) {
        _requesterController.text = ticket.requester;
        _subjectController.text = ticket.subject;
        _descriptionController.text = ticket.description;

        _selectedCategory = ticket.category;
        _selectedPriority = ticket.priority;
      } else {
        _ticketNotFound = true;
      }
    }
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<HelpdeskProvider>();

    String? error;

    if (_ticketId == null) {
      error = provider.addTicket(
        requester: _requesterController.text,
        subject: _subjectController.text,
        description: _descriptionController.text,
        category: _selectedCategory!,
        priority: _selectedPriority!,
      );
    } else {
      error = provider.updateTicket(
        id: _ticketId!,
        requester: _requesterController.text,
        subject: _subjectController.text,
        description: _descriptionController.text,
        category: _selectedCategory!,
        priority: _selectedPriority!,
      );
    }

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _ticketId == null
              ? 'Demande créée avec succès.'
              : 'Demande modifiée avec succès.',
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _requesterController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: const AppHeader(),

      body: _ticketNotFound
          ? const Center(
              child: Text('Ticket introuvable.'),
            )
          : SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 520,
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),

                    child: Form(
                      key: _formKey,

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // Titre principal
                          Text(
                            _ticketId == null
                                ? 'Nouvelle demande'
                                : 'Modifier la demande',
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            'Décrivez votre problème pour obtenir de l’aide.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color:
                                  theme.colorScheme.onSurfaceVariant,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Carte du formulaire
                          AppFormCard(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [

                                AppSectionTitle(
                                title: 'Informations de la demande'
                                ),

                                const SizedBox(height: 20),

                                // Demandeur
                                Text(
                                  'Demandeur',
                                  style: theme.textTheme.labelMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 7),

                                TextFormField(
                                  controller: _requesterController,
                                  decoration: const InputDecoration(
                                    hintText: 'Votre nom',
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // Sujet
                                Text.rich(
                                  TextSpan(
                                    text: 'Sujet de la demande ',
                                    children: [
                                      TextSpan(
                                        text: '*',
                                        style: TextStyle(
                                          color: theme.colorScheme.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                  style: theme.textTheme.labelMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 7),

                                TextFormField(
                                  controller: _subjectController,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Ex. : Problème de connexion Wi-Fi',
                                  ),
                                  validator: (value) {
                                    if (value == null ||
                                        value.trim().isEmpty) {
                                      return 'Le sujet est obligatoire.';
                                    }
                                    return null;
                                  },
                                ),

                                const SizedBox(height: 16),

                                // Description
                                Text(
                                  'Description',
                                  style: theme.textTheme.labelMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 7),

                                TextFormField(
                                  controller: _descriptionController,
                                  maxLines: 4,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Décrivez votre problème...',
                                    alignLabelWithHint: true,
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // Catégorie
                                Text(
                                  'Catégorie',
                                  style: theme.textTheme.labelMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 7),

                                DropdownButtonFormField<TicketCategory>(
                                  initialValue: _selectedCategory,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Sélectionnez une catégorie',
                                  ),
                                  items: TicketCategory.values.map(
                                    (category) {
                                      return DropdownMenuItem<
                                          TicketCategory>(
                                        value: category,
                                        child: Text(category.label),
                                      );
                                    },
                                  ).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedCategory = value;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null) {
                                      return 'Sélectionnez une catégorie.';
                                    }
                                    return null;
                                  },
                                ),

                                const SizedBox(height: 16),

                                // Priorité
                                Text(
                                  'Priorité',
                                  style: theme.textTheme.labelMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 7),

                                DropdownButtonFormField<TicketPriority>(
                                  initialValue: _selectedPriority,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Sélectionnez une priorité',
                                  ),
                                  items: TicketPriority.values.map(
                                    (priority) {
                                      return DropdownMenuItem<
                                          TicketPriority>(
                                        value: priority,
                                        child: Text(priority.label),
                                      );
                                    },
                                  ).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedPriority = value;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null) {
                                      return 'Sélectionnez une priorité.';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Bouton créer / enregistrer
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              onPressed: _submitForm,
                              child: Text(
                                _ticketId == null
                                    ? 'Créer la demande'
                                    : 'Enregistrer les modifications',
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Bouton annuler
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: OutlinedButton(
                              onPressed: () =>
                                  Navigator.pop(context),
                              child: const Text('Annuler'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
