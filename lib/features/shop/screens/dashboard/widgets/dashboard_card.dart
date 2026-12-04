import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ADashboardCard extends StatelessWidget {
  const ADashboardCard({
    super.key,
    required this.title,
    required this.subTitle,
    required this.headingIcon,
    this.deltaPercent,
    this.fallbackMeta = 'All time',
    this.onTap,
  });

  final String title;
  final String subTitle;
  final IconData headingIcon;
  final int? deltaPercent;
  final String fallbackMeta;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final hasDelta = deltaPercent != null;
    final isNegative = (deltaPercent ?? 0) < 0;
    final deltaColor = isNegative ? AColors.error : AColors.success;

    return ARoundedContainer(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AColors.softGrey,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AColors.borderPrimary),
                ),
                child: Icon(
                  headingIcon,
                  size: 15,
                  color: AColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            subTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontFamilyFallback: ['Roboto', 'Noto Sans', 'Arial', 'sans-serif'],
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
              color: AColors.textPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 10),
          if (hasDelta)
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: deltaColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isNegative
                            ? Iconsax.arrow_down_1
                            : Iconsax.arrow_up_2,
                        size: 12,
                        color: deltaColor,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${deltaPercent!.abs()}%',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: deltaColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'vs prior 30d',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AColors.darkGrey,
                    ),
                  ),
                ),
              ],
            )
          else
            Text(
              fallbackMeta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AColors.darkGrey,
              ),
            ),
        ],
      ),
    );
  }
}
