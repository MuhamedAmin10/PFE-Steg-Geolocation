import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_controller.dart';
import 'missions_list_screen.dart';
import 'notifications_screen.dart';

class TechnicianHomeScreen extends StatefulWidget {
  const TechnicianHomeScreen({super.key});

  @override
  State<TechnicianHomeScreen> createState() => _TechnicianHomeScreenState();
}

class _TechnicianHomeScreenState extends State<TechnicianHomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    final pages = <Widget>[
      const MissionsListScreen(completed: false),
      const MissionsListScreen(completed: true),
      const NotificationsScreen(),
      _ProfileScreen(userName: auth.user?.name ?? ''),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('STEG Technician App'),
      ),
      body: IndexedStack(
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'Active'),
          NavigationDestination(icon: Icon(Icons.check_circle_outline), label: 'Completed'),
          NavigationDestination(icon: Icon(Icons.notifications_none), label: 'Alerts'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

class _ProfileScreen extends StatelessWidget {
  const _ProfileScreen({required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Account',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('Name: ${auth.user?.name ?? ''}'),
                Text('Email: ${auth.user?.email ?? ''}'),
                Text('Role: ${auth.user?.role ?? ''}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: auth.loading ? null : () => context.read<AuthController>().logout(),
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
        ),
        const SizedBox(height: 8),
        Text(
          'Logged in as $userName',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54),
        ),
      ],
    );
  }
}
