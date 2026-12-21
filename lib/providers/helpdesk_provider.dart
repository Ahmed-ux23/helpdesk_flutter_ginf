import 'package:flutter/material.dart';
import '../models/thechnician.dart';
import '../models/ticket.dart';
import '../models/intervention.dart';
import '../data/mock_data.dart';

class HelpdeskProvider extends ChangeNotifier {
  final List<Ticket> _tickets = List.from(MockData.initialTickets);
  final List<Intervention> _interventions = List.from(MockData.initialInterventions);
  final List<Technician> _technicians = List.from(MockData.technicians);

  // Getters généraux
  List<Ticket> get allTickets => List.unmodifiable(_tickets);
  List<Technician> get technicians => List.unmodifiable(_technicians);

  // Getters compteurs (pour Membre 1 - Accueil)
  int get openCount => _tickets.where((t) => t.status == TicketStatus.ouvert).length;
  int get inProgressCount => _tickets
      .where((t) => t.status == TicketStatus.affecte || t.status == TicketStatus.enCours)
      .length;
  int get closedCount => _tickets.where((t) => t.status == TicketStatus.cloture).length;

  List<Ticket> get openAndActiveTickets =>
      _tickets.where((t) => t.status != TicketStatus.cloture).toList();
  List<Ticket> get closedTickets =>
      _tickets.where((t) => t.status == TicketStatus.cloture).toList();

  // Recherche par ID
  Ticket? getTicketById(String id) {
    try {
      return _tickets.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  Technician? getTechnicianById(String? id) {
    if (id == null) return null;
    try {
      return _technicians.firstWhere((tech) => tech.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Intervention> getInterventionsForTicket(String ticketId) {
    return _interventions
        .where((i) => i.ticketId == ticketId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Règle 1 : Créer une demande (sujet obligatoire)
  String? addTicket({
    required String requester,
    required String subject,
    required String description,
    required TicketCategory category,
    required TicketPriority priority,
  }) {
    if (subject.trim().isEmpty) {
      return 'Le sujet de la demande est obligatoire.';
    }
    final newTicket = Ticket(
      id: 'TKT-${100 + _tickets.length + 1}',
      requester: requester.trim().isEmpty ? 'Utilisateur Anonyme' : requester.trim(),
      subject: subject.trim(),
      description: description.trim(),
      category: category,
      priority: priority,
    );
    _tickets.insert(0, newTicket);
    notifyListeners();
    return null; // null = succès
  }

  // Modifier une demande existante
  String? updateTicket({
    required String id,
    required String requester,
    required String subject,
    required String description,
    required TicketCategory category,
    required TicketPriority priority,
  }) {
    if (subject.trim().isEmpty) {
      return 'Le sujet de la demande est obligatoire.';
    }
    final ticket = getTicketById(id);
    if (ticket == null) return 'Ticket introuvable.';
    if (ticket.status == TicketStatus.cloture) {
      return 'Impossible de modifier un ticket déjà clôturé.';
    }

    ticket.requester = requester.trim().isEmpty ? 'Utilisateur Anonyme' : requester.trim();
    ticket.subject = subject.trim();
    ticket.description = description.trim();
    ticket.category = category;
    ticket.priority = priority;
    notifyListeners();
    return null;
  }

  // Affecter un technicien
  String? assignTechnician(String ticketId, String technicianId) {
    final ticket = getTicketById(ticketId);
    if (ticket == null) return 'Ticket introuvable.';
    if (ticket.status == TicketStatus.cloture) {
      return 'Ce ticket est déjà clôturé.';
    }

    ticket.technicianId = technicianId;
    if (ticket.status == TicketStatus.ouvert) {
      ticket.status = TicketStatus.affecte;
    }
    notifyListeners();
    return null;
  }

  // Règle 2 : Ajouter une intervention (technicien obligatoire)
  String? addIntervention(String ticketId, String comment) {
    final ticket = getTicketById(ticketId);
    if (ticket == null) return 'Ticket introuvable.';
    if (ticket.technicianId == null) {
      return 'Un ticket ne peut être traité sans technicien affecté.';
    }
    if (comment.trim().isEmpty) {
      return 'Veuillez saisir un commentaire d’intervention.';
    }
    if (ticket.status == TicketStatus.cloture) {
      return 'Impossible d’intervenir sur un ticket clôturé.';
    }

    ticket.status = TicketStatus.enCours;
    _interventions.add(
      Intervention(
        id: 'INT-${_interventions.length + 1}',
        ticketId: ticketId,
        comment: comment.trim(),
        date: DateTime.now(),
      ),
    );
    notifyListeners();
    return null;
  }

  // Règle 3 : Clôturer un ticket (technicien + commentaire obligatoires)
  String? closeTicket(String ticketId, String resolutionComment) {
    final ticket = getTicketById(ticketId);
    if (ticket == null) return 'Ticket introuvable.';
    if (ticket.technicianId == null) {
      return 'Impossible de clôturer un ticket sans technicien affecté.';
    }
    if (resolutionComment.trim().isEmpty) {
      return 'Un commentaire de résolution est obligatoire pour clôturer le ticket.';
    }

    ticket.status = TicketStatus.cloture;
    ticket.closedAt = DateTime.now();
    _interventions.add(
      Intervention(
        id: 'INT-${_interventions.length + 1}',
        ticketId: ticketId,
        comment: '[CLÔTURE] ${resolutionComment.trim()}',
        date: DateTime.now(),
      ),
    );
    notifyListeners();
    return null;
  }
  // Amélioration facultative 1 : Filtrer les tickets par technicien
  List<Ticket> getTicketsByTechnician(String technicianId) {
    return _tickets.where((t) => t.technicianId == technicianId).toList();
  }

  // Amélioration facultative 2 : Calculer le délai de résolution
  String getResolutionDuration(Ticket ticket) {
    if (ticket.status != TicketStatus.cloture || ticket.closedAt == null) {
      return 'En cours';
    }
    final duration = ticket.closedAt!.difference(ticket.createdAt);
    if (duration.inDays >= 1) {
      return '${duration.inDays}j${duration.inHours % 24}h';
    }
    if (duration.inHours >= 1) {
      return '${duration.inHours}h${duration.inMinutes % 60}min';
    }
    return '${duration.inMinutes} min';
  }
}