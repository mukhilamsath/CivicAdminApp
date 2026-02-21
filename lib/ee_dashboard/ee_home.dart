import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/admin_complaint.dart';
import 'approval_hub.dart';

class EEHome extends StatelessWidget {
  const EEHome({super.key});

  Stream<List<AdminComplaint>> stream() {
    return FirebaseFirestore.instance
        .collection('complaints')
        .where('currentOwnerRole', isEqualTo: 'EE')
        .snapshots()
        .map((s) => s.docs.map((d) => AdminComplaint.fromDoc(d)).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDECEA),
      appBar: AppBar(title: const Text("Executive War Room")),
      body: StreamBuilder<List<AdminComplaint>>(
        stream: stream(),
        builder: (_, snap) {
          if (!snap.hasData) return const CircularProgressIndicator();

          return ListView(
            children: snap.data!
                .map((c) => ListTile(
              title: Text("${c.consumerId} • ${c.faultType}"),
              trailing: ElevatedButton(
                  child: const Text("Open Approval"),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ApprovalHub(c)))),
            ))
                .toList(),
          );
        },
      ),
    );
  }
}