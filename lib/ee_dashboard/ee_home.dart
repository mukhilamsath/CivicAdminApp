// lib/ee_dashboard/ee_home.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/complaint_model.dart';
import 'approval_hub.dart';
import 'heatmap_dashboard.dart'; // Import the new heatmap screen

class EEHome extends StatelessWidget {
  const EEHome({super.key});

  Stream<List<ComplaintModel>> _streamEeComplaints() {
    return FirebaseFirestore.instance
        .collection('complaints')
        .where('currentOwnerRole', isEqualTo: 'EE')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => ComplaintModel.fromFirestore(doc))
        .toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      appBar: AppBar(
        title: const Text("Executive War Room"),
        backgroundColor: Colors.red[900],
        foregroundColor: Colors.white,
        actions: [
          // WoW Factor: Proactive Heatmap Button
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Predictive Heatmap',
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HeatmapDashboard())
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<ComplaintModel>>(
        stream: _streamEeComplaints(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final complaints = snapshot.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: complaints.length,
            itemBuilder: (context, index) {
              final comp = complaints[index];
              // Highlight "Proactive Inspection" flags differently
              bool isProactive = comp.status == 'Proactive Inspection Flagged';

              return Card(
                elevation: isProactive ? 8 : 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(
                      color: isProactive ? Colors.orange : Colors.red,
                      width: isProactive ? 2.5 : 1.0
                  ),
                ),
                child: ListTile(
                  title: Text(comp.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(isProactive
                      ? "🚨 AI PREDICTIVE ALERT: Frequent faults in ${comp.category}"
                      : "Status: ${comp.status}"),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: isProactive ? Colors.orange[800] : Colors.red[800]
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ApprovalHub(complaint: comp)),
                    ),
                    child: const Text("Approve"),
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