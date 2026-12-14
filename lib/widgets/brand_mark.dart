import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// The Bioevera leaf mark — reused everywhere the wordmark appears
/// (splash, auth screens) so the driver app reads as the same brand
/// as the bioevera.com storefront.
class BrandLeafMark extends StatelessWidget {
  const BrandLeafMark({
    super.key,
    this.size = 40,
    this.background = AppTheme.cream,
    this.foreground = AppTheme.primaryColor,
  });

  final double size;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(Icons.eco, color: foreground, size: size * 0.6),
    );
  }
}

/// Full lockup: leaf mark + "Bioevera" wordmark in Playfair Display,
/// matching frontend/components/layout/Logo.tsx.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({
    super.key,
    this.markSize = 40,
    this.fontSize = 26,
    this.color = AppTheme.brandInk,
    this.spacing = 10,
  });

  final double markSize;
  final double fontSize;
  final Color color;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandLeafMark(size: markSize),
        SizedBox(width: spacing),
        Text(
          'Bioevera',
          style: GoogleFonts.playfairDisplay(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: color,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}
