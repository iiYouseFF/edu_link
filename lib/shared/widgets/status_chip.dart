import 'package:flutter/material.dart';
import 'package:edu_link/core/theme/app_theme.dart';

enum StatusType { success, error, warning, info }

class StatusChip extends StatelessWidget {
  final String label;
  final StatusType type;
  final bool small;

  const StatusChip({
    super.key,
    required this.label,
    this.type = StatusType.info,
    this.small = false,
  });

  Color get _color {
    switch (type) {
      case StatusType.success:
        return AppColors.success;
      case StatusType.error:
        return AppColors.error;
      case StatusType.warning:
        return AppColors.warning;
      case StatusType.info:
        return AppColors.primary;
    }
  }

  Color get _bgColor {
    switch (type) {
      case StatusType.success:
        return AppColors.successDim;
      case StatusType.error:
        return AppColors.errorDim;
      case StatusType.warning:
        return AppColors.warningDim;
      case StatusType.info:
        return AppColors.primary.withValues(alpha: 0.1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 12,
        vertical: small ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'NunitoSans',
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}

