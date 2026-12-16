# Mini-projet 04 : Application HelpDesk (Flutter)

**Établissement :** ENIAD Berkane — Filière GINF (2026-2027)  
**Module :** Développement mobile multiplateforme  
**Encadrant :** Pr. Mohamed Boudchiche

---

## 1. Présentation du projet

Application mobile Flutter de gestion d'assistance informatique (**HelpDesk**) fonctionnant entièrement en mémoire locale. Elle permet aux utilisateurs de déclarer des incidents (ex. panne réseau) et aux techniciens de prendre en charge, suivre et clôturer les interventions jusqu'à résolution.

### Fonctionnalités principales (MVP)
- **Tableau de bord (Accueil) :** Compteurs dynamiques des tickets ouverts, en cours et clôturés.
- **Liste interactive & Filtres :** Filtrage des tickets par statut, priorité ou catégorie avec gestion des listes vides.
- **Création & Modification :** Formulaire avec validation des champs obligatoires.
- **Cycle de vie & Interventions :** Affectation d'un technicien, ajout d'interventions horodatées et clôture avec commentaire de résolution.
- **Amélioration facultative :** Calcul automatique du délai de résolution (`createdAt` $\rightarrow$ `closedAt`) et filtrage des tickets par technicien.

---

## 2. Règles métier implémentées

1. **Cycle de vie strict :** `Ouvert` $\rightarrow$ `Affecté` $\rightarrow$ `En cours` $\rightarrow$ `Clôturé`.
2. **Sujet obligatoire :** Toute création ou modification d'un ticket sans sujet est refusée.
3. **Technicien obligatoire :** Un ticket ne peut pas passer en traitement (`En cours`) ni recevoir d'intervention sans qu'un technicien ne soit affecté.
4. **Commentaire de clôture obligatoire :** La clôture d'un ticket exige un commentaire de résolution, automatiquement enregistré dans l'historique des interventions.
5. **Réactivité :** L'état partagé est centralisé via `Provider` (`ChangeNotifier`), garantissant la mise à jour instantanée des écrans et compteurs.

---

## 3. Architecture du projet

```text
lib/
├── main.dart                         # Point d'entrée, thème Material 3, Provider et routes nommées
├── models/
│   ├── ticket.dart                   # Modèle Ticket + enums (Category, Priority, Status)
│   ├── intervention.dart             # Modèle Intervention (trace horodatée)
│   └── technician.dart               # Modèle Technician
├── data/
│   └── mock_data.dart                # Jeu de données initial (techniciens, tickets, interventions)
├── providers/
│   └── helpdesk_provider.dart        # État centralisé et règles métier bloquantes
├── screens/
│   ├── home_screen.dart              # Écran d'accueil et statistiques
│   ├── tickets_list_screen.dart      # Liste interactive avec filtres
│   ├── ticket_form_screen.dart       # Formulaire de création / édition
│   ├── ticket_detail_screen.dart     # Détail du ticket et affectation
│   └── intervention_screen.dart      # Saisie d'intervention, historique et clôture
└── widgets/
    ├── status_badge.dart             # Badge visuel de statut
    └── ticket_card.dart              # Carte réutilisable d'un ticket