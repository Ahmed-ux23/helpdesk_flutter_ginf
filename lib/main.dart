import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/helpdesk_provider.dart';
import 'screens/home_screen.dart';
import 'screens/tickets_list_screen.dart';
import 'screens/ticket_detail_screen.dart';
import 'screens/ticket_form_screen.dart';
import 'screens/intervention_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => HelpdeskProvider(),
      child: const HelpDeskApp(),
    ),
  );
}

class HelpDeskApp extends StatelessWidget {
  const HelpDeskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HelpDesk ENIAD',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/tickets': (context) => const TicketsListScreen(),
        '/ticket-detail': (context) => const TicketDetailScreen(),
        '/ticket-form': (context) => const TicketFormScreen(),
        '/interventions': (context) => const InterventionScreen(),
      },
    );
  }
}