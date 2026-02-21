import 'package:flutter/material.dart';
import '../models/admin_complaint.dart';

class StatusBadge extends StatelessWidget {
  final WorkflowStatus status;
  const StatusBadge(this.status, {super.key});

  Color _color() {
    switch (status) {
      case WorkflowStatus.approvedAwaitingExecution:
        return const Color(0xFF1A237E);
      case WorkflowStatus.awaitingApproval:
        return const Color(0xFFC62828);
      case WorkflowStatus.resolved:
        return Colors.green;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(status.name.toUpperCase()),
      backgroundColor: _color().withOpacity(.12),
      labelStyle: TextStyle(color: _color(), fontWeight: FontWeight.w600),
    );
  }
}