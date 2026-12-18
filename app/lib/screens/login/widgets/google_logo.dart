// ignore_for_file: app_lints/avoid_using_hardcoded_colors

import 'package:flutter/material.dart';

/// Default square dimension for the Google brand monogram.
const _defaultLogoSize = 20.0;

/// ViewBox dimension of the official Google G vector geometry.
const _viewBoxSize = 24.0;

/// Official Google brand palette used exclusively for the multicolor G mark.
const _googleBlue = Color(0xFF4285F4);
const _googleGreen = Color(0xFF34A853);
const _googleYellow = Color(0xFFFBBC05);
const _googleRed = Color(0xFFEA4335);

/// Crisp vector Google "G" mark used alongside the Google sign-in action.
class GoogleLogo extends StatelessWidget {
  /// Creates a Google brand mark sized to [size].
  const GoogleLogo({this.size = _defaultLogoSize, super.key});

  /// Width and height of the rendered brand mark in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: const CustomPaint(painter: _GoogleLogoPainter()),
      ),
    );
  }
}

/// Paints the four-color Google "G" vector paths scaled from a 24×24 viewBox.
class _GoogleLogoPainter extends CustomPainter {
  /// Creates a painter for the official Google "G" mark.
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _viewBoxSize, size.height / _viewBoxSize);

    final bluePath = Path()
      ..moveTo(23.49, 12.27)
      ..cubicTo(23.49, 11.48, 23.42, 10.73, 23.30, 10.00)
      ..lineTo(12.00, 10.00)
      ..lineTo(12.00, 14.51)
      ..lineTo(18.47, 14.51)
      ..cubicTo(18.18, 15.99, 17.33, 17.24, 16.07, 18.09)
      ..lineTo(16.07, 21.09)
      ..lineTo(19.93, 21.09)
      ..cubicTo(22.19, 19.00, 23.49, 15.92, 23.49, 12.27)
      ..close();

    final greenPath = Path()
      ..moveTo(12.00, 24.00)
      ..cubicTo(15.24, 24.00, 17.95, 22.92, 19.93, 21.09)
      ..lineTo(16.07, 18.09)
      ..cubicTo(14.99, 18.81, 13.62, 19.25, 12.00, 19.25)
      ..cubicTo(8.87, 19.25, 6.22, 17.14, 5.27, 14.29)
      ..lineTo(1.29, 14.29)
      ..lineTo(1.29, 17.38)
      ..cubicTo(3.26, 21.30, 7.31, 24.00, 12.00, 24.00)
      ..close();

    final yellowPath = Path()
      ..moveTo(5.27, 14.29)
      ..cubicTo(5.02, 13.57, 4.89, 12.80, 4.89, 12.00)
      ..cubicTo(4.89, 11.20, 5.03, 10.43, 5.27, 9.71)
      ..lineTo(5.27, 6.62)
      ..lineTo(1.29, 6.62)
      ..cubicTo(0.47, 8.24, 0.00, 10.06, 0.00, 12.00)
      ..cubicTo(0.00, 13.94, 0.47, 15.76, 1.29, 17.38)
      ..lineTo(5.27, 14.29)
      ..close();

    final redPath = Path()
      ..moveTo(12.00, 4.75)
      ..cubicTo(13.77, 4.75, 15.35, 5.36, 16.60, 6.55)
      ..lineTo(20.02, 3.13)
      ..cubicTo(17.95, 1.19, 15.24, 0.00, 12.00, 0.00)
      ..cubicTo(7.31, 0.00, 3.26, 2.70, 1.29, 6.62)
      ..lineTo(5.27, 9.71)
      ..cubicTo(6.22, 6.86, 8.87, 4.75, 12.00, 4.75)
      ..close();

    canvas
      ..drawPath(bluePath, Paint()..color = _googleBlue)
      ..drawPath(greenPath, Paint()..color = _googleGreen)
      ..drawPath(yellowPath, Paint()..color = _googleYellow)
      ..drawPath(redPath, Paint()..color = _googleRed)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _GoogleLogoPainter oldDelegate) => false;
}
