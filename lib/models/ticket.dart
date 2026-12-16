enum TicketCategory { reseau, materiel, logiciel, acces }

enum TicketPriority { basse, moyenne, haute, critique }

enum TicketStatus { ouvert, affecte, enCours, cloture }

extension TicketCategoryExt on TicketCategory {
  String get label {
    switch (this) {
      case TicketCategory.reseau:
        return 'Réseau';
      case TicketCategory.materiel:
        return 'Matériel';
      case TicketCategory.logiciel:
        return 'Logiciel';
      case TicketCategory.acces:
        return 'Accès / Compte';
    }
  }
}

extension TicketPriorityExt on TicketPriority {
  String get label {
    switch (this) {
      case TicketPriority.basse:
        return 'Basse';
      case TicketPriority.moyenne:
        return 'Moyenne';
      case TicketPriority.haute:
        return 'Haute';
      case TicketPriority.critique:
        return 'Critique';
    }
  }
}

extension TicketStatusExt on TicketStatus {
  String get label {
    switch (this) {
      case TicketStatus.ouvert:
        return 'Ouvert';
      case TicketStatus.affecte:
        return 'Affecté';
      case TicketStatus.enCours:
        return 'En cours';
      case TicketStatus.cloture:
        return 'Clôturé';
    }
  }
}

class Ticket {
  final String id;
  String requester;
  String subject;
  String description;
  TicketCategory category;
  TicketPriority priority;
  TicketStatus status;
  String? technicianId;
  final DateTime createdAt;
  DateTime? closedAt;

  Ticket({
    required this.id,
    required this.requester,
    required this.subject,
    required this.description,
    required this.category,
    required this.priority,
    this.status = TicketStatus.ouvert,
    this.technicianId,
    DateTime? createdAt,
    this.closedAt,
  }) : createdAt = createdAt ?? DateTime.now();
}