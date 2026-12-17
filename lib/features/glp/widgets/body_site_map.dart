import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';

import '../../../core/constants/glp_medications.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/glp_l10n_helpers.dart';

/// Minimalist Apple-Health-inspired 6-site anatomical silhouette map for
/// GLP-1 subcutaneous injection rotation (arms, abdomen, thighs).
class LumiBodySiteMap extends StatelessWidget {
  final InjectionSite recommendedSite;
  final Map<InjectionSite, DateTime> lastUsedBySite;
  final ValueChanged<InjectionSite> onSelectSite;
  final double width;
  final double height;

  const LumiBodySiteMap({
    super.key,
    required this.recommendedSite,
    required this.lastUsedBySite,
    required this.onSelectSite,
    this.width = 114,
    this.height = 196,
  });

  // Normalized (x, y) coordinates on the front-facing silhouette (user's left is viewer's right).
  static const _sitePositions = <InjectionSite, Offset>{
    InjectionSite.armRight: Offset(0.18, 0.34),
    InjectionSite.armLeft: Offset(0.82, 0.34),
    InjectionSite.abdomenRight: Offset(0.40, 0.50),
    InjectionSite.abdomenLeft: Offset(0.60, 0.50),
    InjectionSite.thighRight: Offset(0.37, 0.77),
    InjectionSite.thighLeft: Offset(0.63, 0.77),
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BodySilhouettePainter(
                fillColor: cs.onSurface.withValues(alpha: isDark ? 0.06 : 0.05),
                strokeColor: cs.onSurface.withValues(alpha: isDark ? 0.18 : 0.15),
              ),
            ),
          ),
          for (final entry in _sitePositions.entries)
            _SiteHotspot(
              site: entry.key,
              left: entry.value.dx * width - 22,
              top: entry.value.dy * height - 22,
              isRecommended: entry.key == recommendedSite,
              isUsed: lastUsedBySite.containsKey(entry.key),
              onTap: () {
                HapticFeedback.selectionClick();
                onSelectSite(entry.key);
              },
            ),
        ],
      ),
    );
  }
}

class _SiteHotspot extends StatelessWidget {
  final InjectionSite site;
  final double left;
  final double top;
  final bool isRecommended;
  final bool isUsed;
  final VoidCallback onTap;

  const _SiteHotspot({
    required this.site,
    required this.left,
    required this.top,
    required this.isRecommended,
    required this.isUsed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dotColor =
        isRecommended
            ? AppColors.primary
            : isUsed
            ? AppColors.levelViolet.withValues(alpha: 0.78)
            : cs.onSurface.withValues(alpha: 0.32);

    final l10n = AppLocalizations.of(context);
    final label = l10n != null ? localizedSiteName(l10n, site) : site.key;

    return Positioned(
      left: left,
      top: top,
      width: 44,
      height: 44,
      child: Semantics(
        button: true,
        selected: isRecommended,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(
            child: Container(
              width: isRecommended ? 22 : 14,
              height: isRecommended ? 22 : 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    isRecommended
                        ? AppColors.primary.withValues(alpha: 0.24)
                        : Colors.transparent,
                border:
                    isRecommended
                        ? Border.all(
                          color: AppColors.primary.withValues(alpha: 0.65),
                          width: 1.4,
                        )
                        : null,
              ),
              child: Center(
                child: Container(
                  width: isRecommended ? 10 : 8,
                  height: isRecommended ? 10 : 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                    border: Border.all(
                      color: cs.surface,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BodySilhouettePainter extends CustomPainter {
  final Color fillColor;
  final Color strokeColor;

  const _BodySilhouettePainter({
    required this.fillColor,
    required this.strokeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillPaint =
        Paint()
          ..color = fillColor
          ..style = PaintingStyle.fill;
    final strokePaint =
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    // Minimalist rounded head
    final headCenter = Offset(w * 0.5, h * 0.11);
    final headRadius = w * 0.12;
    canvas.drawCircle(headCenter, headRadius, fillPaint);
    canvas.drawCircle(headCenter, headRadius, strokePaint);

    // Smooth front-facing torso + arms + thighs outline
    final body =
        Path()
          // Neck left -> left shoulder -> left arm
          ..moveTo(w * 0.43, h * 0.19)
          ..quadraticBezierTo(w * 0.30, h * 0.21, w * 0.20, h * 0.26)
          ..quadraticBezierTo(w * 0.11, h * 0.34, w * 0.12, h * 0.50)
          ..quadraticBezierTo(w * 0.13, h * 0.55, w * 0.19, h * 0.54)
          ..quadraticBezierTo(w * 0.23, h * 0.44, w * 0.27, h * 0.34)
          // Waist & left hip -> left thigh
          ..quadraticBezierTo(w * 0.29, h * 0.46, w * 0.27, h * 0.58)
          ..quadraticBezierTo(w * 0.26, h * 0.74, w * 0.30, h * 0.94)
          ..quadraticBezierTo(w * 0.36, h * 0.97, w * 0.43, h * 0.94)
          ..lineTo(w * 0.47, h * 0.65)
          ..quadraticBezierTo(w * 0.50, h * 0.63, w * 0.53, h * 0.65)
          // Right thigh -> right hip -> waist
          ..lineTo(w * 0.57, h * 0.94)
          ..quadraticBezierTo(w * 0.64, h * 0.97, w * 0.70, h * 0.94)
          ..quadraticBezierTo(w * 0.74, h * 0.74, w * 0.73, h * 0.58)
          ..quadraticBezierTo(w * 0.71, h * 0.46, w * 0.73, h * 0.34)
          // Right arm -> right shoulder -> neck right
          ..quadraticBezierTo(w * 0.77, h * 0.44, w * 0.81, h * 0.54)
          ..quadraticBezierTo(w * 0.87, h * 0.55, w * 0.88, h * 0.50)
          ..quadraticBezierTo(w * 0.89, h * 0.34, w * 0.80, h * 0.26)
          ..quadraticBezierTo(w * 0.70, h * 0.21, w * 0.57, h * 0.19)
          ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Subtle abdomen guide hairline
    final guidePaint =
        Paint()
          ..color = strokeColor.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
    canvas.drawCircle(Offset(w * 0.5, h * 0.50), w * 0.02, guidePaint);
  }

  @override
  bool shouldRepaint(covariant _BodySilhouettePainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.strokeColor != strokeColor;
}
