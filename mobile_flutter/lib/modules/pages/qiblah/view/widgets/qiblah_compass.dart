import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../controller/qiblah_cubit.dart';
import '../../controller/qiblah_math.dart';

/// Compass dial with the Kaaba marker and the qiblah needle.
///
/// The dial is painted once into its own layer and only rotated by the
/// heading, so sensor updates cost a transform, not a repaint.
class QiblahCompass extends StatelessWidget {
  const QiblahCompass({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final size = math.min(c.maxWidth, c.maxHeight).clamp(0.0, 440.0);
        return Center(
          child: SizedBox.square(
            dimension: size,
            child: BlocBuilder<QiblahCubit, QiblahState>(
              buildWhen: (a, b) =>
                  a.heading != b.heading ||
                  a.qiblah != b.qiblah ||
                  a.aligned != b.aligned,
              builder: (context, s) => _CompassBody(size: size, state: s),
            ),
          ),
        );
      },
    );
  }
}

class _CompassBody extends StatelessWidget {
  const _CompassBody({required this.size, required this.state});

  final double size;
  final QiblahState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final aligned = state.aligned;
    final glow = aligned ? AppColors.success : palette.primary;
    final heading = state.heading ?? 0;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Halo: soft shadow, turns into a green glow when aligned.
        AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          width: size * 0.94,
          height: size * 0.94,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: glow.withValues(alpha: aligned ? 0.55 : 0.18),
                blurRadius: aligned ? size * 0.12 : size * 0.06,
                spreadRadius: aligned ? size * 0.015 : 0,
              ),
            ],
          ),
        ),
        Transform.rotate(
          angle: -heading * math.pi / 180,
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.square(size * 0.94),
              painter: _DialPainter(
                qiblah: state.qiblah,
                face: palette.card,
                faceEdge: palette.primaryBg,
                motif: palette.primary,
                isDark: context.isDarkTheme,
              ),
            ),
          ),
        ),
        // Fixed lubber line: where the top of the phone points.
        Positioned(
          top: 0,
          child: CustomPaint(
            size: Size(size * 0.085, size * 0.075),
            painter: _PointerPainter(
              color: aligned ? AppColors.success : AppColors.secondary,
              outline: palette.card,
            ),
          ),
        ),
        _Hub(size: size * 0.3, state: state),
      ],
    );
  }
}

/// Centre disc with the current heading.
class _Hub extends StatelessWidget {
  const _Hub({required this.size, required this.state});

  final double size;
  final QiblahState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final h = state.heading;
    final color = state.aligned ? AppColors.success : palette.primaryDark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: palette.card,
        border: Border.all(
          color: color.withValues(alpha: 0.85),
          width: size * 0.035,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: size * 0.12,
            offset: Offset(0, size * 0.03),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.12),
        child: FittedBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                h == null ? '—' : '${convertToArabic(h.round().toString())}°',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 30,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: context.isDarkTheme ? palette.text : color,
                ),
              ),
              Text(
                h == null ? 'جارٍ القراءة' : QiblahMath.cardinal(h),
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 13,
                  color: palette.textSub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fixed triangle at 12 o'clock.
class _PointerPainter extends CustomPainter {
  _PointerPainter({required this.color, required this.outline});

  final Color color;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawShadow(path, Colors.black, 3, false);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.08
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_PointerPainter old) =>
      old.color != color || old.outline != outline;
}

/// The rotating dial: green bezel with ticks and labels, a face with an
/// eight-pointed star, and (once located) the qiblah needle and Kaaba.
class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.qiblah,
    required this.face,
    required this.faceEdge,
    required this.motif,
    required this.isDark,
  });

  final double? qiblah;
  final Color face;
  final Color faceEdge;
  final Color motif;
  final bool isDark;

  static const _gold = AppColors.secondary;
  static const _goldLight = AppColors.secondaryLight;
  static const _goldDark = AppColors.secondaryDark;

  static double _rad(double deg) => deg * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    canvas.translate(r, r);

    final bezelInner = r * 0.8;

    // Bezel.
    final bezelRect = Rect.fromCircle(center: Offset.zero, radius: r);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF06797A), Color(0xFF022E2F)]
              : const [AppColors.primary, AppColors.primaryDark],
        ).createShader(bezelRect),
    );
    canvas.drawCircle(
      Offset.zero,
      r - r * 0.012,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.012
        ..color = _gold.withValues(alpha: 0.75),
    );

    // Face.
    final faceRect = Rect.fromCircle(center: Offset.zero, radius: bezelInner);
    canvas.drawCircle(
      Offset.zero,
      bezelInner,
      Paint()
        ..shader = RadialGradient(
          colors: [face, Color.lerp(face, faceEdge, 0.9)!],
          stops: const [0.55, 1],
        ).createShader(faceRect),
    );
    canvas.drawCircle(
      Offset.zero,
      bezelInner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.014
        ..color = _gold.withValues(alpha: 0.9),
    );

    _paintMotif(canvas, r);
    _paintTicks(canvas, r);
    _paintLabels(canvas, r);

    final q = qiblah;
    if (q != null) {
      _paintTolerance(canvas, r, q);
      _paintNeedle(canvas, r, q);
      _paintKaaba(canvas, r, q);
    }
  }

  /// Eight-pointed star (two squares) and cross hairs on the face.
  void _paintMotif(Canvas canvas, double r) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.006
      ..color = motif.withValues(alpha: 0.16);
    for (var i = 0; i < 4; i++) {
      final a = _rad(i * 45.0);
      final dir = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(dir * r * 0.78, -dir * r * 0.78, line);
    }
    final starR = r * 0.46;
    final star = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.008
      ..color = motif.withValues(alpha: 0.22);
    for (final rot in const [0.0, 45.0]) {
      canvas.save();
      canvas.rotate(_rad(rot));
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: starR * math.sqrt2,
          height: starR * math.sqrt2,
        ),
        star,
      );
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, r * 0.62, star);
  }

  void _paintTicks(Canvas canvas, double r) {
    final outer = r * 0.955;
    for (var d = 0; d < 360; d += 2) {
      final major = d % 30 == 0;
      final mid = d % 10 == 0;
      final len = major
          ? r * 0.075
          : mid
          ? r * 0.05
          : r * 0.025;
      final paint = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = major
            ? r * 0.014
            : mid
            ? r * 0.009
            : r * 0.005
        ..color = d == 0
            ? _goldLight
            : Colors.white.withValues(alpha: major || mid ? 0.95 : 0.55);
      final a = _rad(d.toDouble());
      final dir = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(dir * outer, dir * (outer - len), paint);
    }
  }

  /// Cardinal letters (ش ق ج غ) and every-30° numbers, top facing outwards.
  void _paintLabels(Canvas canvas, double r) {
    const cardinals = {0: 'ش', 90: 'ق', 180: 'ج', 270: 'غ'};
    for (var d = 0; d < 360; d += 30) {
      final cardinal = cardinals[d];
      final tp = TextPainter(
        text: TextSpan(
          text: cardinal ?? convertToArabic(d.toString()),
          style: TextStyle(
            fontFamily: AppFonts.kitab,
            fontSize: cardinal != null ? r * 0.1 : r * 0.058,
            fontWeight: cardinal != null ? FontWeight.w800 : FontWeight.w600,
            height: 1,
            color: d == 0
                ? _goldLight
                : Colors.white.withValues(alpha: cardinal != null ? 1 : 0.85),
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      canvas.save();
      canvas.rotate(_rad(d.toDouble()));
      tp.paint(canvas, Offset(-tp.width / 2, -r * 0.815 - tp.height));
      canvas.restore();
    }
  }

  /// Gold arc on the bezel spanning the alignment tolerance.
  void _paintTolerance(Canvas canvas, double r, double q) {
    final band = r * 0.03;
    const span = QiblahCubit.alignIn;
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r - band / 2),
      _rad(q - 90 - span),
      _rad(span * 2),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = band
        ..strokeCap = StrokeCap.round
        ..color = _goldLight,
    );
  }

  /// Tapered two-tone gold needle towards the Kaaba, with a short green tail.
  void _paintNeedle(Canvas canvas, double r, double q) {
    canvas.save();
    canvas.rotate(_rad(q));
    final tip = -r * 0.6;
    final w = r * 0.075;
    final head = Path()
      ..moveTo(0, tip)
      ..lineTo(w, 0)
      ..lineTo(0, r * 0.06)
      ..lineTo(-w, 0)
      ..close();
    canvas.drawShadow(head, Colors.black, r * 0.03, false);
    canvas.drawPath(
      head,
      Paint()
        ..shader = const LinearGradient(
          colors: [_goldLight, _gold, _goldDark],
          stops: [0, 0.5, 0.5],
        ).createShader(Rect.fromLTRB(-w, tip, w, 0)),
    );
    final tail = Path()
      ..moveTo(0, r * 0.3)
      ..lineTo(w * 0.7, 0)
      ..lineTo(-w * 0.7, 0)
      ..close();
    canvas.drawPath(
      tail,
      Paint()..color = AppColors.primaryDark.withValues(alpha: 0.85),
    );
    canvas.restore();
  }

  /// Gold medallion with a small Kaaba at the end of the needle.
  void _paintKaaba(Canvas canvas, double r, double q) {
    final a = _rad(q);
    final centre = Offset(math.sin(a), -math.cos(a)) * r * 0.69;
    final mr = r * 0.085;
    final disc = Rect.fromCircle(center: centre, radius: mr);
    canvas.drawShadow(Path()..addOval(disc), Colors.black, r * 0.02, false);
    canvas.drawCircle(
      centre,
      mr,
      Paint()
        ..shader = const RadialGradient(
          colors: [_goldLight, _goldDark],
        ).createShader(disc),
    );
    canvas.drawCircle(
      centre,
      mr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.01
        ..color = Colors.white,
    );

    // The Kaaba, standing along the needle: black cube, gold belt and door.
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.rotate(a);
    final k = mr;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: k, height: k * 0.92),
        Radius.circular(k * 0.08),
      ),
      Paint()..color = const Color(0xFF15151B),
    );
    canvas.drawRect(
      Rect.fromLTWH(-k / 2, -k * 0.24, k, k * 0.12),
      Paint()..color = _goldLight,
    );
    canvas.drawRect(
      Rect.fromLTWH(k * 0.12, k * 0.02, k * 0.16, k * 0.36),
      Paint()..color = _gold,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.qiblah != qiblah ||
      old.face != face ||
      old.faceEdge != faceEdge ||
      old.motif != motif ||
      old.isDark != isDark;
}
