import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../utils/constants/colors.dart';

/// Compact table row action buttons with crisp hover highlights and tooltips.
class ATableActionButtons extends StatelessWidget {
  const ATableActionButtons({
    super.key,
    this.view = false,
    this.edit = true,
    this.delete = true,
    this.onViewPressed,
    this.onEditPressed,
    this.onDeletePressed,
  });

  final bool view;
  final bool edit;
  final bool delete;
  final VoidCallback? onViewPressed;
  final VoidCallback? onEditPressed;
  final VoidCallback? onDeletePressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (view)
          _RowActionButton(
            tooltip: 'View',
            icon: Iconsax.eye,
            iconColor: AColors.textSecondary,
            hoverColor: AColors.softGrey,
            onPressed: onViewPressed,
          ),
        if (edit)
          _RowActionButton(
            tooltip: 'Edit',
            icon: Iconsax.edit_2,
            iconColor: AColors.primary,
            hoverColor: AColors.primarySoft,
            onPressed: onEditPressed,
          ),
        if (delete)
          _RowActionButton(
            tooltip: 'Delete',
            icon: Iconsax.trash,
            iconColor: AColors.error,
            hoverColor: AColors.error.withValues(alpha: 0.08),
            onPressed: onDeletePressed,
          ),
      ],
    );
  }
}

class _RowActionButton extends StatelessWidget {
  const _RowActionButton({
    required this.tooltip,
    required this.icon,
    required this.iconColor,
    required this.hoverColor,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color iconColor;
  final Color hoverColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        hoverColor: hoverColor,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 17, color: iconColor),
        ),
      ),
    );
  }
}
