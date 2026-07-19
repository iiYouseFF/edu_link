import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:edu_link/core/theme/app_theme.dart';

class UserAvatar extends StatelessWidget {
  final String? url;
  final double radius;
  final String? initials;

  const UserAvatar({
    super.key,
    this.url,
    this.radius = 20,
    this.initials,
  });

  @override
  Widget build(BuildContext context) {
    final displayInitials = initials ?? '?';

    if (url == null || url!.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.primary.withValues(alpha: 0.2),
        child: Text(
          displayInitials,
          style: TextStyle(
            fontFamily: 'NunitoSans',
            fontSize: radius * 0.7,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.surfaceLight,
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: url!,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          placeholder: (_, __) => const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          errorWidget: (_, __, ___) => Text(
            displayInitials,
            style: TextStyle(
              fontFamily: 'NunitoSans',
              fontSize: radius * 0.7,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

