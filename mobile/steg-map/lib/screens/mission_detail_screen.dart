import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/mission.dart';
import '../state/auth_controller.dart';

class MissionDetailScreen extends StatefulWidget {
  const MissionDetailScreen({super.key, required this.missionId});

  final int missionId;

  @override
  State<MissionDetailScreen> createState() => _MissionDetailScreenState();
}

class _MissionDetailScreenState extends State<MissionDetailScreen> {
  late Future<Mission> _future;
  bool _sendingAction = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Mission> _load() {
    return context.read<AuthController>().apiClient.fetchMissionDetail(widget.missionId);
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  Future<void> _sendAction(String action) async {
    setState(() {
      _sendingAction = true;
    });

    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<AuthController>().apiClient.sendTimeLog(widget.missionId, action);
      messenger.showSnackBar(SnackBar(content: Text('Action "$action" sent.')));
      await _refresh();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _sendingAction = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mission #${widget.missionId}')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<Mission>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('Error: ${snapshot.error ?? 'No mission data'}'),
                  ),
                ],
              );
            }

            final mission = snapshot.data!;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mission.type ?? 'Mission',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        _line('Reference', mission.reference),
                        _line('Status', mission.status),
                        _line('Priority', mission.priority),
                        _line('SLA', mission.slaLevel),
                        _line('Description', mission.description),
                        _line('Address', mission.location.address),
                        _line('Gouvernorat', mission.location.gouvernorat),
                        _line('Delegation', mission.location.delegation),
                        _line('Started', _fmt(mission.startedAt)),
                        _line('Completed', _fmt(mission.completedAt)),
                        _line('Due', _fmt(mission.dueAt)),
                        _line('Working time', '${mission.totalWorkingTimeMinutes ?? 0} min'),
                        _line('On-site time', '${mission.onSiteTimeMinutes ?? 0} min'),
                        _line('Travel time', '${mission.travelTimeMinutes ?? 0} min'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: _sendingAction ? null : () => _sendAction('start_work'),
                      child: const Text('Start'),
                    ),
                    FilledButton.tonal(
                      onPressed: _sendingAction ? null : () => _sendAction('pause'),
                      child: const Text('Pause'),
                    ),
                    FilledButton.tonal(
                      onPressed: _sendingAction ? null : () => _sendAction('resume'),
                      child: const Text('Resume'),
                    ),
                    FilledButton(
                      onPressed: _sendingAction ? null : () => _sendAction('complete'),
                      style: FilledButton.styleFrom(backgroundColor: Colors.green.shade700),
                      child: const Text('Complete'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _line(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text('$label: ${value == null || value.isEmpty ? '-' : value}'),
    );
  }

  String _fmt(DateTime? date) {
    if (date == null) {
      return '-';
    }
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }
}
