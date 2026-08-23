import 'package:flutter/material.dart';
import '../../models/evidence_model.dart';
import '../../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final EvidenceStatus status;
  final bool isSmall;

  const StatusBadge({
    super.key,
    required this.status,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textColor;
    IconData icon;

    switch (status) {
      case EvidenceStatus.submitted:
        bg = AppColors.statusSubmitted.withValues(alpha: 0.15);
        textColor = const Color(0xFF94A3B8);
        icon = Icons.hourglass_top;
        break;
      case EvidenceStatus.aiScreened:
        bg = AppColors.statusAiScreened.withValues(alpha: 0.15);
        textColor = const Color(0xFFA78BFA);
        icon = Icons.auto_awesome;
        break;
      case EvidenceStatus.inReview:
        bg = AppColors.statusInReview.withValues(alpha: 0.15);
        textColor = const Color(0xFFFBBF24);
        icon = Icons.pending_actions;
        break;
      case EvidenceStatus.approved:
        bg = AppColors.statusApproved.withValues(alpha: 0.15);
        textColor = const Color(0xFF34D399);
        icon = Icons.verified;
        break;
      case EvidenceStatus.rejected:
        bg = AppColors.statusRejected.withValues(alpha: 0.15);
        textColor = const Color(0xFFF87171);
        icon = Icons.cancel;
        break;
      case EvidenceStatus.needsInfo:
        bg = AppColors.statusNeedsInfo.withValues(alpha: 0.15);
        textColor = const Color(0xFFF472B6);
        icon = Icons.help_outline;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 8 : 12,
        vertical: isSmall ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isSmall ? 12 : 14, color: textColor),
          const SizedBox(width: 5),
          Text(
            status.displayName,
            style: TextStyle(
              color: textColor,
              fontSize: isSmall ? 11 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
