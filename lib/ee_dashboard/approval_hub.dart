import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/complaint_model.dart';

class ApprovalHub extends StatefulWidget {
  final ComplaintModel complaint;
  const ApprovalHub({super.key, required this.complaint});

  @override
  State<ApprovalHub> createState() => _ApprovalHubState();
}

class _ApprovalHubState extends State<ApprovalHub> {
  final _budgetController = TextEditingController();

  Future<void> _approveAction(String actionLabel) async {
    // EE can: Sanction emergency repair, Deploy special team, Allocate funds [cite: 138, 139, 140]
    await FirebaseFirestore.instance
        .collection('complaints')
        .doc(widget.complaint.complaintId)
        .update({
      'allocatedBudget': double.tryParse(_budgetController.text) ?? 0.0,
      'eeActionTaken': actionLabel,
      'lastUpdated': Timestamp.now(),
      'status': 'Executive Sanctioned',
      'priority': 'EMERGENCY', // Escalated safety risk priority
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // Logic to identify if this was a predictive maintenance flag
    bool isProactive = widget.complaint.status == 'Proactive Inspection Flagged';

    return Scaffold(
      appBar: AppBar(
        title: const Text("Executive War Room"),
        backgroundColor: isProactive ? Colors.orange[800] : Colors.red[900],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isProactive) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  border: Border.all(color: Colors.orange),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.orange),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "PREDICTIVE ALERT: High failure probability detected based on Ward frequency data.",
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // AI Root Cause Analysis Display
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue),
              ),
              child: Row(
                children: [
                  const Icon(Icons.psychology, color: Colors.blue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "AI Root Cause: ${widget.complaint.category}", // Auto-categorized via LLM
                      style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            const Text("Level 3 Escalation Approval", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Issue: ${widget.complaint.title}"),
            const SizedBox(height: 20),

            TextField( // Action for Fund Allocation [cite: 140]
              controller: _budgetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Allocate Emergency Funds (INR)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.currency_rupee),
              ),
            ),
            const SizedBox(height: 30),

            const Text("Executive Sanctions:", style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon( // Sanction Emergency Repair [cite: 138]
                icon: const Icon(Icons.flash_on),
                onPressed: () => _approveAction("Sanction Emergency Repair"),
                label: const Text("Sanction Emergency Repair"),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon( // Deploy Special Team [cite: 139]
                icon: const Icon(Icons.groups),
                onPressed: () => _approveAction("Deploy Special Team"),
                label: const Text("Deploy Special Team"),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon( // Approve Equipment Replacement [cite: 141]
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700]),
                icon: const Icon(Icons.settings_input_component),
                onPressed: () => _approveAction("Approve Equipment Replacement"),
                label: const Text("Approve Equipment Replacement"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}