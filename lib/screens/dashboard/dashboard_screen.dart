// lib/screens/dashboard/dashboard_screen.dart
//
// Minimal placeholder — links to every screen in the app so you can
// poke around after registering. Replace with the real role-aware
// dashboard once SessionBloc is wired.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aspire ERP'),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F4C75)),
        titleTextStyle: const TextStyle(color: Color(0xFF0F4C75),
            fontSize: 18, fontWeight: FontWeight.w700),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: GridView.count(
              crossAxisCount: MediaQuery.of(context).size.width >= 700 ? 3 : 2,
              mainAxisSpacing: 12, crossAxisSpacing: 12,
              childAspectRatio: 1.3,
              shrinkWrap: true,
              children: const [
                _Tile(label: 'Teacher desk',     icon: Icons.dashboard_rounded,    route: '/teacher',         color: Colors.indigo),
                _Tile(label: 'New enquiry',      icon: Icons.help_outline_rounded, route: '/enquiry',         color: Colors.blue),
                _Tile(label: 'Enquiries',        icon: Icons.list_alt_rounded,     route: '/enquiry/list',    color: Colors.cyan),
                _Tile(label: 'New application',  icon: Icons.assignment_rounded,   route: '/application/new', color: Colors.purple),
                _Tile(label: 'Applications',     icon: Icons.folder_open_rounded,  route: '/application/list',color: Colors.deepPurple),
                _Tile(label: 'Register tenant',  icon: Icons.add_business_rounded, route: '/register',        color: Colors.green),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final String label;
  final IconData icon;
  final String route;
  final MaterialColor color;
  const _Tile({required this.label, required this.icon, required this.route, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.shade100),
      ),
      color: color.shade50,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push(route),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color.shade700),
              const SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                      color: color.shade900)),
            ],
          ),
        ),
      ),
    );
  }
}
