import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/admin_complaint.dart';

class ApprovalHub extends StatelessWidget {
  final AdminComplaint complaint;
  const ApprovalHub(this.complaint, {super.key});

  Future<void> approve() async {
    final ref = FirebaseFirestore.instance.collection('complaints').doc(complaint.id);

    final log = ActionLog(
      actorRole: OwnerRole.EE,
      action: "Repair Approved",
      remarks: "Return to AE for execution",
      timestamp: DateTime.now(),
    );

    await ref.update({
      'approvalStatus': ApprovalStatus.sanctioned.name,
      'workflowStatus': WorkflowStatus.approvedAwaitingExecution.name,
      'currentOwnerRole': OwnerRole.AE.name,
      'historyLogs': FieldValue.arrayUnion([log.toMap()])
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Executive Approval Hub")),
      body: Center(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC62828)),
          onPressed: approve,
          child: const Text("Sanction Emergency Repair"),
        ),
      ),
    );
  }
}