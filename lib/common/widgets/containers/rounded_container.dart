import 'package:flutter/material.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

/// A hairline-bordered surface container with subtle elevation and optional hover feedback.
class ARoundedContainer extends StatefulWidget {
  const ARoundedContainer({
    super.key,
    this.child,
    this.width,
    this.height,
    this.margin,
    this.showShadow = true,
    this.showBorder = false,
    this.padding = const EdgeInsets.all(ASizes.md),
    this.borderColor = AColors.borderPrimary,
    this.radius = ASizes.cardRadiusMd,
    this.backgroundColor = AColors.white,
    this.onTap,
  });

  final Widget? child;
  final double radius;
  final double? width;
  final double? height;
  final bool showBorder;
  final bool showShadow;
  final Color borderColor;
  final EdgeInsets? margin;
  final EdgeInsets padding;
  final Color backgroundColor;
  final void Function()? onTap;

  @override
  State<ARoundedContainer> createState() => _ARoundedContainerState();
}

class _ARoundedContainerState extends State<ARoundedContainer> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isCardSurface =
        widget.backgroundColor == AColors.white && widget.showShadow;
    final hasBorder = widget.showBorder || isCardSurface;
    final effectiveBorderColor = _hovered && widget.onTap != null
        ? AColors.borderSecondary
        : widget.borderColor;

    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      width: widget.width,
      height: widget.height,
      padding: widget.padding,
      margin: widget.margin,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(widget.radius),
        border: hasBorder ? Border.all(color: effectiveBorderColor) : null,
        boxShadow: isCardSurface
            ? [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: _hovered && widget.onTap != null ? 0.06 : 0.03,
                  ),
                  blurRadius: _hovered && widget.onTap != null ? 8 : 3,
                  offset: const Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: widget.child,
    );

    if (widget.onTap == null) return box;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: box,
      ),
    );
  }
}
