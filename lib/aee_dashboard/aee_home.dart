import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/complaint_model.dart';
import '../widgets/status_badge.dart';
import '../widgets/escalation_timer.dart';
import 'intervention.dart';

class AEEHome extends StatelessWidget {
  const AEEHome({super.key});

  // Stream complaints where currentOwnerRole is AEE
  Stream<List<ComplaintModel>> _streamAeeComplaints() {
    return FirebaseFirestore.instance
        .collection('complaints')
        .where('currentOwnerRole', isEqualTo: 'AEE')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => ComplaintModel.fromFirestore(doc))
        .toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Division Escalation Queue"),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder<List<ComplaintModel>>(
        stream: _streamAeeComplaints(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No active AEE escalations."));
          }

          final complaints = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: complaints.length,
            itemBuilder: (context, index) {
              final comp = complaints[index];

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(
                    "${comp.category.toUpperCase()} • ${comp.title}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      // Monitors 48-hour rule
                      EscalationTimer(lastUpdated: comp.lastUpdated),
                      const SizedBox(height: 4),
                      StatusBadge(status: comp.status),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.engineering_outlined, size: 30, color: Colors.deepPurple),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InterventionScreen(complaint: comp),
                      ),
                    ),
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