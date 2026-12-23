# HelpDesk ENIAD

Application mobile et web de gestion de tickets de support informatique (HelpDesk), développée avec **Flutter** et **Provider** dans le cadre de la filière Génie Informatique (GINF2) à l'ENIAD Berkane (2026–2027).

Elle permet de suivre le cycle de vie complet d'un ticket : tableau de bord KPI, liste avec filtres, création, consultation des détails, ajout d'interventions horodatées et clôture.

---

## Maquettes Figma

* [HelpDesk ENIAD — Maquettes Figma](https://www.figma.com/design/StDnUiyT3lPLGRE3HLLFRq/HelpDesk-ENIAD---Maquettes?node-id=0-1&t=yNSAZ5xQoMEicx9F-1)

---

## Fonctionnalités

* **Tableau de bord (`HomeScreen`)** : vue d'ensemble avec compteurs KPI (tickets ouverts, en cours, clôturés) et accès rapides vers la liste et la création de tickets.
* **Liste des tickets (`TicketsListScreen`)** : affichage sous forme de cartes réutilisables (`TicketCard`) avec filtrage dynamique par **statut**, **priorité** et **catégorie**.
* **Détail d'un ticket (`TicketDetailScreen`)** : consultation complète des informations du ticket, gestion et accès direct à l'historique des interventions.
* **Interventions & clôture (`InterventionScreen`)** : ajout d'interventions horodatées (bloqué si aucun technicien n'est affecté), historique chronologique et clôture avec commentaire de résolution obligatoire.
* **Formulaire de création (`TicketFormScreen`)** : création d'un nouveau ticket *(en cours d'intégration)*.
* **Design System centralisé (`AppTheme`)** : palette homogène Deep Indigo (`#4F46E5`) / Slate (`#0F172A`) / fond clair (`#F8FAFC`), cartes blanches plates avec bordure (`#E2E8F0`) et badges réutilisables (`StatusBadge`, `PriorityBadge`).

---

## Navigation & Routes

La navigation repose sur des routes nommées centralisées dans `lib/main.dart` :

| Route | Écran | Rôle |
| :--- | :--- | :--- |
| `/` | `HomeScreen` | Page d'accueil et KPI |
| `/tickets` | `TicketsListScreen` | Liste des tickets et filtres |
| `/ticket-form` | `TicketFormScreen` | Formulaire de création d'un ticket |
| `/ticket-detail` | `TicketDetailScreen` | Détail d'un ticket *(argument : `ticket.id`)* |
| `/interventions` | `InterventionScreen` | Historique et ajout d'interventions *(argument : `ticket.id`)* |

**Parcours utilisateur :**  
`Accueil (/)` → `Liste (/tickets)` → `Détail (/ticket-detail)` → `Interventions (/interventions)`  
*(avec accès rapide vers `/ticket-form` depuis l'Accueil et la Liste).*

---

## Architecture du projet

```text
helpdesk_app/
├── lib/
│   ├── data/
│   │   └── mock_data.dart            # Données simulées (tickets, techniciens, interventions)
│   ├── models/
│   │   ├── intervention.dart         # Modèle Intervention
│   │   ├── thechnician.dart          # Modèle Technicien
│   │   └── ticket.dart               # Modèle Ticket, statuts, priorités et catégories
│   ├── providers/
│   │   └── helpdesk_provider.dart    # Gestion d'état centralisée (ChangeNotifier)
│   ├── screens/
│   │   ├── home_screen.dart          # Tableau de bord (/)
│   │   ├── intervention_screen.dart  # Interventions et clôture (/interventions)
│   │   ├── ticket_detail_screen.dart # Détail d'un ticket (/ticket-detail)
│   │   ├── ticket_form_screen.dart   # Formulaire nouveau ticket (/ticket-form)
│   │   └── tickets_list_screen.dart  # Liste et filtres (/tickets)
│   ├── theme/
│   │   └── app_theme.dart            # Thème global Material et palette de couleurs
│   ├── widgets/
│   │   ├── status_badge.dart         # Badges StatusBadge et PriorityBadge
│   │   └── ticket_card.dart          # Carte ticket réutilisable
│   └── main.dart                     # Point d'entrée, Provider et routes nommées
├── pubspec.yaml                      # Dépendances Flutter
└── README.md
```

---

## Technologies & Packages

* **Flutter** & **Dart**
* **Provider** (`ChangeNotifierProvider`) pour la gestion d'état globale
* **Material Design** avec thème personnalisé (`AppTheme.lightTheme`)

---

## Installation et exécution

1. **Cloner le dépôt :**
   ```bash
   git clone [https://github.com/Ahmed-ux23/helpdesk_flutter_ginf.git](https://github.com/Ahmed-ux23/helpdesk_flutter_ginf.git)
   cd helpdesk_flutter_ginf
   ```

2. **Installer les dépendances :**
   ```bash
   flutter pub get
   ```

3. **Vérifier le code :**
   ```bash
   flutter analyze
   ```

4. **Lancer l'application :**
   ```bash
   flutter run -d edge
   ```
   *(Ou remplacez `edge` par `chrome`, un émulateur Android ou un appareil physique.)*

---

## Répartition de l'équipe

| Membre | Rôle / Module | Fichiers principaux |
| :--- | :--- | :--- |
| **Ahmed Derouich** (Membre 1) | Accueil, navigation & Design System | `main.dart`, `app_theme.dart`, `status_badge.dart`, `home_screen.dart` |
| **Fatima Zahra Chadid** (Membre 2) | Liste des tickets & filtres | `tickets_list_screen.dart`, `ticket_card.dart` |
| **Lina Zaazaa** (Membre 3) | Formulaire de création de ticket | `ticket_form_screen.dart` |
| **Brahim Guechati** (Membre 4) | Détail d'un ticket | `ticket_detail_screen.dart` |
| **Nada Chergui** (Membre 5) | Interventions & clôture de ticket | `intervention_screen.dart` |

---

## Workflow Git de l'équipe

Chaque fonctionnalité est développée sur une branche dédiée puis intégrée dans `main` via une **Pull Request** :

```bash
git checkout main
git pull origin main
git checkout -b feat/nom-de-la-fonctionnalite
# ... modifications ...
flutter analyze
git add .
git commit -m "feat: description courte"
git push -u origin feat/nom-de-la-fonctionnalite
```