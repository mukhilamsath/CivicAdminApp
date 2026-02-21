import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/admin_complaint.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/escalation_timer.dart';
import 'intervention.dart';

class AEEHome extends StatelessWidget {
  const AEEHome({super.key});

  Stream<List<AdminComplaint>> stream() {
    return FirebaseFirestore.instance
        .collection('complaints')
        .where('currentOwnerRole', isEqualTo: 'AEE')
        .snapshots()
        .map((s) => s.docs.map((d) => AdminComplaint.fromDoc(d)).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Division Escalation Queue")),
      body: StreamBuilder<List<AdminComplaint>>(
        stream: stream(),
        builder: (c, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());

          final list = snap.data!;
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final comp = list[i];

              return Card(
                child: ListTile(
                  title: Text("${comp.consumerId} • ${comp.faultType}"),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EscalationTimer(lastUpdated: comp.lastUpdated),
                      StatusBadge(comp.workflowStatus),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.engineering),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => InterventionScreen(comp))),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}