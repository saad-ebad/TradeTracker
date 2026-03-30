import 'package:flutter/material.dart';
import '../model/attendance_model.dart';

class AttendanceStatusButtons extends StatelessWidget {
  final AttendanceStatus currentStatus;
  final Function(AttendanceStatus) onStatusSelected;

  const AttendanceStatusButtons({
    super.key,
    required this.currentStatus,
    required this.onStatusSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildButton(
          status: AttendanceStatus.present,
          label: 'Present',
          icon: Icons.check,
          color: Colors.green,
        ),
        const SizedBox(width: 6),
        _buildButton(
          status: AttendanceStatus.absent,
          label: 'Absent',
          icon: Icons.close,
          color: Colors.red,
        ),
        const SizedBox(width: 6),
        _buildButton(
          status: AttendanceStatus.halfDay,
          label: 'Half Day',
          icon: Icons.access_time,
          color: Colors.orange,
        ),
      ],
    );
  }

  Widget _buildButton({
    required AttendanceStatus status,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = currentStatus == status;
    return Expanded(
      child: ElevatedButton(
        onPressed: () => onStatusSelected(status),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? color : Colors.white,
          foregroundColor: isSelected ? Colors.white : Colors.grey.shade700,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: isSelected ? color : Colors.grey.shade300,
              width: 1.5,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}