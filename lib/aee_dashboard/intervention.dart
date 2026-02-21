import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/admin_complaint.dart';

class InterventionScreen extends StatelessWidget {
  final AdminComplaint complaint;
  const InterventionScreen(this.complaint, {super.key});

  Future<void> setDeadline(DateTime date) async {
    final ref = FirebaseFirestore.instance.collection('complaints').doc(complaint.id);

    final log = ActionLog(
      actorRole: OwnerRole.AEE,
      action: "Deadline Assigned",
      remarks: date.toString(),
      timestamp: DateTime.now(),
    );

    await ref.update({
      'aeeDeadline': Timestamp.fromDate(date),
      'historyLogs': FieldValue.arrayUnion([log.toMap()])
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AEE Intervention")),
      body: Center(
        child: ElevatedButton(
          child: const Text("Set 24hr Deadline"),
          onPressed: () => setDeadline(DateTime.now().add(const Duration(hours: 24))),
        ),
      ),
    );
  }
}