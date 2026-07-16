import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:edu_link/core/theme/app_theme.dart';
import 'package:edu_link/shared/widgets/gradient_button.dart';

enum AttendanceStatus { present, absent, late }

class MarkAttendanceScreen extends ConsumerWidget {
  final String sessionId;

  const MarkAttendanceScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mark Attendance')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                itemCount: 5,
                itemBuilder: (context, index) {
                  return _StudentAttendanceRow(
                    name: 'Student ${index + 1}',
                    onStatusChanged: (_) {},
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: GradientButton(
                label: 'Save Attendance',
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentAttendanceRow extends StatelessWidget {
  final String name;
  final ValueChanged<AttendanceStatus> onStatusChanged;

  const _StudentAttendanceRow({
    required this.name,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.surfaceLighter,
            child: Text(
              name.substring(name.length - 1),
              style: const TextStyle(color: AppColors.onSurface),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(name, style: Theme.of(context).textTheme.bodyMedium),
          ),
          _StatusButton(
            icon: Icons.check_rounded,
            color: AppColors.success,
            label: 'P',
            onTap: () => onStatusChanged(AttendanceStatus.present),
          ),
          const SizedBox(width: 6),
          _StatusButton(
            icon: Icons.close_rounded,
            color: AppColors.error,
            label: 'A',
            onTap: () => onStatusChanged(AttendanceStatus.absent),
          ),
          const SizedBox(width: 6),
          _StatusButton(
            icon: Icons.schedule_rounded,
            color: AppColors.warning,
            label: 'L',
            onTap: () => onStatusChanged(AttendanceStatus.late),
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _StatusButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}
