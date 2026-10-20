import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../services/share/share_content.dart';
import '../../utils/constant/app_assets.dart';
import '../../utils/constant/app_fonts.dart';
import '../../utils/constant/app_string.dart';

/// Colour schemes the user can pick for a share image.
enum ShareCardTheme {
  emerald(
    label: 'زمردي',
    colors: [Color(0xFF0B8F72), Color(0xFF064E3B)],
    text: Colors.white,
    textSub: Color(0xCCFFFFFF),
    accent: Color(0xFFFFCB47),
  ),
  parchment(
    label: 'عاجي',
    colors: [Color(0xFFFFFBF0), Color(0xFFF1E4C6)],
    text: Color(0xFF2B2418),
    textSub: Color(0xFF6B5B3E),
    accent: Color(0xFFB7860B),
  ),
  night(
    label: 'ليلي',
    colors: [Color(0xFF1C2B3D), Color(0xFF0B121A)],
    text: Color(0xFFF1F1F5),
    textSub: Color(0xB3F1F1F5),
    accent: Color(0xFFFFCB47),
  );

  const ShareCardTheme({
    required this.label,
    required this.colors,
    required this.text,
    required this.textSub,
    required this.accent,
  });

  final String label;
  final List<Color> colors;
  final Color text;
  final Color textSub;
  final Color accent;
}

/// The shareable image: content on a decorated background with a faint
/// logo + app-name watermark and an app footer.
///
/// Laid out in fixed logical pixels ([width] wide, at least [minHeight] tall,
/// i.e. 9:16 like a WhatsApp status) and captured at 3x, so the output does
/// not depend on the device's screen or text-scale settings. Long texts make
/// the card taller instead of shrinking the font below [_minFont].
class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.content, required this.theme});

  final ShareContent content;
  final ShareCardTheme theme;

  static const double width = 360;
  static const double minHeight = 640;
  static const double _hPadding = 38;
  static const double _maxFont = 30;
  static const double _minFont = 16;

  /// Room the main text may take before the card starts growing.
  static const double _textBox = 340;

  String get _body =>
      content.kind == ShareKind.ayah ? '﴿ ${content.text} ﴾' : content.text;

  TextStyle _bodyStyle(double size) => TextStyle(
    fontFamily: AppFonts.quran,
    fontSize: size,
    height: 1.9,
    color: theme.text,
  );

  /// Largest font (0.5 steps) whose text fits [_textBox].
  double _fitFontSize() {
    const maxWidth = width - _hPadding * 2;
    final painter = TextPainter(
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    var lo = _minFont, hi = _maxFont;
    while (hi - lo > 0.5) {
      final mid = (lo + hi) / 2;
      painter
        ..text = TextSpan(text: _body, style: _bodyStyle(mid))
        ..layout(maxWidth: maxWidth);
      painter.height <= _textBox ? lo = mid : hi = mid;
    }
    painter.dispose();
    return lo;
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          width: width,
          constraints: const BoxConstraints(minHeight: minHeight),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: theme.colors,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _StarPatternPainter(
                    theme.accent.withValues(alpha: 0.07),
                  ),
                ),
              ),
              Positioned.fill(child: _Watermark(theme: theme)),
              Positioned.fill(child: _Frame(color: theme.accent)),
              IntrinsicHeight(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: minHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      _hPadding,
                      44,
                      _hPadding,
                      34,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _KindBadge(label: content.kind.label, theme: theme),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Column(
                            children: [
                              Text(
                                _body,
                                textAlign: TextAlign.center,
                                style: _bodyStyle(_fitFontSize()),
                              ),
                              // Azkar show the zikr alone; ayahs and
                              // hadiths name their source under it.
                              if (content.kind != ShareKind.zikr) ...[
                                const SizedBox(height: 22),
                                _Ornament(color: theme.accent),
                                const SizedBox(height: 14),
                                Text(
                                  content.source,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppFonts.kitab,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: theme.accent,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        _Footer(theme: theme),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Large, faint logo with the app name, centred behind the content.
class _Watermark extends StatelessWidget {
  const _Watermark({required this.theme});

  final ShareCardTheme theme;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Opacity(
          opacity: theme == ShareCardTheme.parchment ? 0.09 : 0.07,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(AppAssets.logo, width: 250, height: 250),
              Text(
                AppString.appTitle,
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  color: theme.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Double rounded border inset from the edges.
class _Frame extends StatelessWidget {
  const _Frame({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.withValues(alpha: 0.55), width: 1.2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withValues(alpha: 0.22)),
            ),
          ),
        ),
      ),
    );
  }
}

/// "آية قرآنية" / "حديث شريف" / "ذِكر" between two fading lines.
class _KindBadge extends StatelessWidget {
  const _KindBadge({required this.label, required this.theme});

  final String label;
  final ShareCardTheme theme;

  @override
  Widget build(BuildContext context) {
    Widget line(bool start) => Expanded(
      child: Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.accent.withValues(alpha: 0),
              theme.accent.withValues(alpha: 0.7),
            ],
            begin: start ? Alignment.centerRight : Alignment.centerLeft,
            end: start ? Alignment.centerLeft : Alignment.centerRight,
          ),
        ),
      ),
    );
    return Row(
      children: [
        line(true),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: theme.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: theme.accent.withValues(alpha: 0.6)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: theme.accent,
            ),
          ),
        ),
        line(false),
      ],
    );
  }
}

/// Three small diamonds separating the text from its source.
class _Ornament extends StatelessWidget {
  const _Ornament({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget diamond(double size, double alpha) => Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: size,
        height: size,
        color: color.withValues(alpha: alpha),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        diamond(5, 0.5),
        const SizedBox(width: 10),
        diamond(8, 0.9),
        const SizedBox(width: 10),
        diamond(5, 0.5),
      ],
    );
  }
}

/// Logo, app name and where to get it.
class _Footer extends StatelessWidget {
  const _Footer({required this.theme});

  final ShareCardTheme theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(AppAssets.logo, width: 34, height: 34),
        const SizedBox(width: 8),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppString.appTitle,
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 19,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: theme.text,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Repeating eight-pointed stars (two overlapping squares), drawn as thin
/// outlines for an Islamic geometric texture.
class _StarPatternPainter extends CustomPainter {
  _StarPatternPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 48.0;
    const r = 14.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    Path square(Offset c, double angle) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = angle + i * math.pi / 2;
        final p = c + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
    }

    for (var y = 0.0; y < size.height + cell; y += cell) {
      final shift = ((y / cell).round().isOdd) ? cell / 2 : 0.0;
      for (var x = -cell; x < size.width + cell; x += cell) {
        final c = Offset(x + shift, y);
        canvas
          ..drawPath(square(c, 0), paint)
          ..drawPath(square(c, math.pi / 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_StarPatternPainter old) => old.color != color;
}
