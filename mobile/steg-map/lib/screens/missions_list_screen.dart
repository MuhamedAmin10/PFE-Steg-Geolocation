import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/mission.dart';
import '../state/auth_controller.dart';
import 'mission_detail_screen.dart';

class MissionsListScreen extends StatefulWidget {
  const MissionsListScreen({super.key, required this.completed});

  final bool completed;

  @override
  State<MissionsListScreen> createState() => _MissionsListScreenState();
}

class _MissionsListScreenState extends State<MissionsListScreen> {
  late Future<List<Mission>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Mission>> _load() {
    final api = context.read<AuthController>().apiClient;
    return widget.completed ? api.fetchCompletedMissions() : api.fetchActiveMissions();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.completed ? 'Completed Missions' : 'Active Missions';

    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<Mission>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Error: ${snapshot.error}'),
                ),
              ],
            );
          }

          final missions = snapshot.data ?? <Mission>[];
          if (missions.isEmpty) {
            return ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('$title is empty.'),
                ),
              ],
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: missions.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                );
              }

              final mission = missions[index - 1];
              final dueAt = mission.dueAt;

              return Card(
                child: ListTile(
                  title: Text('#${mission.id} - ${mission.type ?? 'Mission'}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ref: ${mission.reference ?? '-'}'),
                      Text('Status: ${mission.status ?? '-'} | Priority: ${mission.priority ?? '-'}'),
                      Text('Due: ${dueAt != null ? DateFormat('yyyy-MM-dd HH:mm').format(dueAt) : '-'}'),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => MissionDetailScreen(missionId: mission.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
