import '../models/thechnician.dart';
import '../models/ticket.dart';
import '../models/intervention.dart';

class MockData {
  static final List<Technician> technicians = [
    const Technician(id: 'tech_1', name: 'Youssef Alami', specialty: 'Réseau & Sécurité'),
    const Technician(id: 'tech_2', name: 'Salma Bennani', specialty: 'Systèmes & Logiciels'),
    const Technician(id: 'tech_3', name: 'Karim Tazi', specialty: 'Matériel & Poste de travail'),
  ];

  static final List<Ticket> initialTickets = [
    Ticket(
      id: 'TKT-101',
      requester: 'Pr. Kaddari',
      subject: 'Coupure Wi-Fi Salle B2',
      description: 'Aucun accès internet sur les postes de la salle B2 depuis 9h00.',
      category: TicketCategory.reseau,
      priority: TicketPriority.haute,
      status: TicketStatus.ouvert,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    Ticket(
      id: 'TKT-102',
      requester: 'Service Scolarité',
      subject: 'Imprimante réseau bloquée',
      description: 'Bourrage papier récurrent et erreur pilote sur le poste accueil.',
      category: TicketCategory.materiel,
      priority: TicketPriority.moyenne,
      status: TicketStatus.enCours,
      technicianId: 'tech_3',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Ticket(
      id: 'TKT-103',
      requester: 'Admin ENIAD',
      subject: 'Activation compte VPN',
      description: 'Besoin d’un accès VPN pour le télétravail.',
      category: TicketCategory.acces,
      priority: TicketPriority.basse,
      status: TicketStatus.cloture,
      technicianId: 'tech_1',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      closedAt: DateTime.now().subtract(const Duration(days: 1, hours: 20)),
    ),
  ];

  static final List<Intervention> initialInterventions = [
    Intervention(
      id: 'INT-1',
      ticketId: 'TKT-102',
      comment: 'Diagnostic effectué sur place, nettoyage des rouleaux en cours.',
      date: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    Intervention(
      id: 'INT-2',
      ticketId: 'TKT-103',
      comment: 'Certificat VPN généré et testé avec succès. Ticket résolu.',
      date: DateTime.now().subtract(const Duration(days: 1, hours: 20)),
    ),
  ];
}