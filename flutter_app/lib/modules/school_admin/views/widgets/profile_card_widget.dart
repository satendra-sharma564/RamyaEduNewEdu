import 'package:flutter/material.dart';
import 'package:ramyaedu_app/core/theme/app_theme.dart';

class ProfileCardWidget extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const ProfileCardWidget({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.border,
        ),
      ),
      child: child,
    );
  }
}
