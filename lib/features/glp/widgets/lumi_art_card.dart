import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Resolves Light (`<stem>-light.webp`) vs Dark (`<stem>.webp`) full-bleed Lumi
/// card artwork paths cleanly.
String lumiThemedCardPath(String darkAssetPath, Brightness brightness) {
  if (brightness == Brightness.dark) return darkAssetPath;
  final dot = darkAssetPath.lastIndexOf('.');
  if (dot <= 0) return darkAssetPath;
  return '${darkAssetPath.substring(0, dot)}-light${darkAssetPath.substring(dot)}';
}

/// Consistent card surface tones matched pixel-for-pixel to the Lumi card
/// artworks so right-aligned illustrations blend seamlessly with zero seams.
Color lumiCardSurface(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0E1822)
        : const Color(0xFFF7F4EE);

/// Calm neutral hairline card border — avoids neon RGB rainbow outlines while
/// preserving subtle surface separation in both Light and Dark themes.
Color lumiCardBorder(BuildContext context, [Color? accent]) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark
      ? Colors.white.withValues(alpha: 0.08)
      : const Color(0xFF1B1F3B).withValues(alpha: 0.08);
}

List<BoxShadow> lumiCardShadow(BuildContext context, [Color? accent]) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  if (isDark) {
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.28),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ];
  }
  return [
    BoxShadow(
      color: (accent ?? const Color(0xFF1B1F3B)).withValues(alpha: 0.07),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];
}

/// Tactile press-scale wrapper (0.978 on press, 120ms ease-out + selection haptic)
/// so interactive cards feel physically responsive rather than static flat boxes.
class LumiPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final BorderRadius borderRadius;

  const LumiPressable({
    super.key,
    required this.child,
    required this.onTap,
    required this.borderRadius,
  });

  @override
  State<LumiPressable> createState() => _LumiPressableState();
}

class _LumiPressableState extends State<LumiPressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.978 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onHighlightChanged: (v) {
            if (_pressed != v) setState(() => _pressed = v);
          },
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onTap();
          },
          borderRadius: widget.borderRadius,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Full-bleed Lumi illustrated card with guaranteed full-width sizing,
/// uncropped right-aligned studio artwork (`BoxFit.contain`), protective
/// text-side fade scrim so copy never collides with art, and automatic RTL flip.
class LumiArtCard extends StatelessWidget {
  final String assetPath;
  final Widget child;
  final double minHeight;
  final double artReserveWidth;
  final double borderRadius;
  final Color? accentColor;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const LumiArtCard({
    super.key,
    required this.assetPath,
    required this.child,
    this.minHeight = 114,
    this.artReserveWidth = 132,
    this.borderRadius = 24,
    this.accentColor,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final resolved = lumiThemedCardPath(assetPath, brightness);
    final radius = BorderRadius.circular(borderRadius);
    final surface = lumiCardSurface(context);
    final effectiveReserve = artReserveWidth < 130 ? 130.0 : artReserveWidth;

    final content = Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: radius,
        border: Border.all(color: lumiCardBorder(context, accentColor)),
        boxShadow: lumiCardShadow(context, accentColor),
      ),
      child: Stack(
        children: [
          // Uncropped artwork aligned to the end edge (flipped cleanly in RTL).
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Transform.flip(
                flipX: isRtl,
                child: Image.asset(
                  resolved,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerRight,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                  errorBuilder: (_, __, ___) => ColoredBox(color: surface),
                ),
              ),
            ),
          ),
          // Soft protective scrim so start-side copy is always 100% legible.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [
                      surface,
                      surface.withValues(alpha: 0.94),
                      surface.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.48, 0.70],
                  ),
                ),
              ),
            ),
          ),
          // Start-side copy with guaranteed clearance from the artwork zone.
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: effectiveReserve),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return LumiPressable(onTap: onTap!, borderRadius: radius, child: content);
  }
}

/// Compact 2×2 Bento illustrated card with soft corner radial glow and a crisp
/// transparent Lumi sprite tucked cleanly into the bottom-end corner.
class LumiBentoArtCard extends StatelessWidget {
  final String spritePath;
  final Color accentColor;
  final double height;
  final double spriteSize;
  final Widget child;
  final VoidCallback? onTap;

  const LumiBentoArtCard({
    super.key,
    required this.spritePath,
    required this.accentColor,
    required this.child,
    this.height = 152,
    this.spriteSize = 72,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(22);

    final box = Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: lumiCardSurface(context),
        borderRadius: radius,
        border: Border.all(color: lumiCardBorder(context, accentColor)),
        boxShadow: lumiCardShadow(context, accentColor),
        gradient: RadialGradient(
          center: AlignmentDirectional.bottomEnd.resolve(
            Directionality.of(context),
          ),
          radius: 1.15,
          colors: [
            accentColor.withValues(alpha: isDark ? 0.13 : 0.09),
            lumiCardSurface(context),
          ],
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -4,
            bottom: -4,
            child: IgnorePointer(
              child: Opacity(
                opacity: isDark ? 0.92 : 0.96,
                child: Image.asset(
                  spritePath,
                  width: spriteSize,
                  height: spriteSize,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: child,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return box;
    return LumiPressable(onTap: onTap!, borderRadius: radius, child: box);
  }
}

/// Bespoke Lumi section card for charts, rotation grids, checklists & settings
/// — uses a soft corner radial aura (never harsh diagonal stripes) and an
/// optional subtle header emblem only when trailing space is clear.
class LumiSectionCard extends StatelessWidget {
  final Widget child;
  final String? cornerSpritePath;
  final Color accentColor;
  final double cornerSpriteSize;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const LumiSectionCard({
    super.key,
    required this.child,
    required this.accentColor,
    this.cornerSpritePath,
    this.cornerSpriteSize = 54,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(24);
    final surface = lumiCardSurface(context);

    final card = Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: radius,
        border: Border.all(color: lumiCardBorder(context, accentColor)),
        boxShadow: lumiCardShadow(context),
        gradient: RadialGradient(
          center: AlignmentDirectional.topEnd.resolve(
            Directionality.of(context),
          ),
          radius: 1.15,
          colors: [
            accentColor.withValues(alpha: isDark ? 0.11 : 0.06),
            surface,
          ],
        ),
      ),
      child: Stack(
        children: [
          if (cornerSpritePath != null)
            PositionedDirectional(
              top: 6,
              end: 8,
              child: IgnorePointer(
                child: Opacity(
                  opacity: isDark ? 0.22 : 0.18,
                  child: Image.asset(
                    cornerSpritePath!,
                    width: cornerSpriteSize,
                    height: cornerSpriteSize,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );

    if (onTap == null) return card;
    return LumiPressable(onTap: onTap!, borderRadius: radius, child: card);
  }
}
