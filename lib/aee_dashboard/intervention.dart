import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/complaint_model.dart';

class InterventionScreen extends StatefulWidget {
  final ComplaintModel complaint;
  const InterventionScreen({super.key, required this.complaint});

  @override
  State<InterventionScreen> createState() => _InterventionScreenState();
}

class _InterventionScreenState extends State<InterventionScreen> {
  final _resourceController = TextEditingController();
  DateTime? _selectedDeadline;

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() => _selectedDeadline = picked);
    }
  }

  Future<void> _applyIntervention() async {
    // AEE can: Reassign, Allocate resources, and Set deadline [cite: 119, 122, 123]
    await FirebaseFirestore.instance
        .collection('complaints')
        .doc(widget.complaint.complaintId)
        .update({
      'aeeDeadline': _selectedDeadline != null ? Timestamp.fromDate(_selectedDeadline!) : null,
      'additionalResources': _resourceController.text.trim(),
      'lastUpdated': Timestamp.now(),
      'status': 'Under Division Review',
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AEE Intervention")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Complaint: ${widget.complaint.title}", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const Text("Set Resolution Deadline:"), // [cite: 123]
            ListTile(
              title: Text(_selectedDeadline == null
                  ? "No Deadline Set"
                  : "Deadline: ${_selectedDeadline!.toLocal()}".split(' ')[0]),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDeadline,
            ),
            const SizedBox(height: 20),
            const Text("Allocate Resources / Reassign Team:"), // [cite: 120, 121]
            TextField(
              controller: _resourceController,
              decoration: const InputDecoration(hintText: "Enter team names or equipment required"),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _applyIntervention,
              child: const Center(child: Text("Update Escalation")),
            )
          ],
        ),
      ),
    );
  }
}