import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/mushaf_layout.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Draws one mushaf page from its [layout] in the page font [family], line
/// for line like the printed 1421H Madani mushaf: justified ayah lines,
/// decorated surah headers and the basmala, with the surah / juz header and
/// the page number around the 15 lines.
///
/// The page sits in a decorative frame ([MushafFrame]). Portrait (and
/// landscape tablets) fit the whole page; landscape phones size the text to
/// the width and scroll.
class MushafTextPage extends StatelessWidget {
  const MushafTextPage({
    super.key,
    required this.layout,
    required this.family,
    this.selected = const {},
    this.onAyahTap,
    this.onAyahLongPress,
  });

  final MushafPageLayout layout;
  final String family;

  /// (surah, ayah) pairs highlighted on the page.
  final Set<(int, int)> selected;
  final void Function(int surah, int ayah)? onAyahTap;
  final void Function(int surah, int ayah)? onAyahLongPress;

  /// Space between the screen edge and the frame.
  static const double _margin = 6;

  /// Widest natural line of the whole mushaf (pages 3-604), in em, plus room
  /// for the gaps between words. Using one value keeps the text the same
  /// size on every page, as in print.
  static const double _lineEm = 16.15 * 1.05;

  /// Line height in em of the page font (ascent + descent of QPC V2).
  static const double _lineHeightEm = 1.8;

  /// Most a line may be stretched to fill a tall screen.
  static const double _maxLineHeightEm = 2.3;

  /// Pages 1-2 are printed larger, in a few centred lines.
  bool get _opening => layout.page <= 2;

  /// Line height of the opening pages relative to a normal line.
  static const double _openingRowScale = 1.25;

  static const List<int> _juzStarts = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182, 201, 222, 242, 262, 282, //
    302, 322, 342, 362, 382, 402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  static int juzOf(int page) =>
      _juzStarts.lastIndexWhere((start) => start <= page) + 1;

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: LayoutBuilder(builder: _build),
      ),
    );
  }

  Widget _build(BuildContext context, BoxConstraints c) {
    final scroll = context.isLandscape && !context.isLargeScreen;
    const chromeH = _PageHeader.height + _PageNumber.height;
    const outer = MushafFrame.inset;
    // The opening pages sit in an extra frame and have taller lines.
    final opening = _opening ? _OpeningFrame.inset : EdgeInsets.zero;
    final rowScale = _opening ? _openingRowScale : 1.0;
    final rows = _opening
        ? layout.lines.length * rowScale
        : MushafLayoutRepository.linesPerPage.toDouble();
    final width =
        c.maxWidth - _margin * 2 - outer.horizontal - opening.horizontal;
    final em = _opening ? layout.widestLineEm * 1.45 : _lineEm;

    var fontSize = width / em;
    var lineH = fontSize * _lineHeightEm;
    if (!scroll) {
      // Fill the height like a printed page: the text is sized by the width
      // and the lines spread over the height (shrinking the text only when
      // 15 lines would not fit).
      final rowH =
          (c.maxHeight -
              _margin * 2 -
              outer.vertical -
              chromeH -
              opening.vertical) /
          rows;
      fontSize = math.min(fontSize, rowH / _lineHeightEm);
      lineH = math.min(rowH, fontSize * _maxLineHeightEm);
    }
    final blockW = fontSize * em;
    final contentW = blockW + opening.horizontal;

    final lines = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final line in layout.lines)
          SizedBox(
            height: lineH * rowScale,
            width: blockW,
            child: _line(context, line, fontSize, lineH),
          ),
      ],
    );

    final body = _opening ? _OpeningFrame(child: lines) : lines;
    final content = SizedBox(
      width: contentW,
      child: Column(
        mainAxisSize: scroll ? MainAxisSize.min : MainAxisSize.max,
        children: [
          _PageHeader(surah: layout.firstSurah, juz: juzOf(layout.page)),
          if (scroll)
            body
          else
            Expanded(
              child: Center(
                // Safety net against rounding: never overflow the page.
                child: FittedBox(fit: BoxFit.scaleDown, child: body),
              ),
            ),
          _PageNumber(page: layout.page),
        ],
      ),
    );
    final page = Padding(
      padding: const EdgeInsets.all(_margin),
      child: Center(
        child: SizedBox(
          height: scroll ? null : c.maxHeight - _margin * 2,
          child: MushafFrame(child: content),
        ),
      ),
    );
    return scroll ? SingleChildScrollView(child: page) : page;
  }

  Widget _line(
    BuildContext context,
    MushafLine line,
    double fontSize,
    double lineH,
  ) {
    final color = context.palette.text;
    return switch (line) {
      SurahHeaderLine(:final surah) => _SurahHeader(
        surah: surah,
        height: lineH,
      ),
      // بسم الله الرحمن الرحيم in the page-1 font (first words of 1:1).
      BasmalaLine() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final glyph in const ['ﱁ', 'ﱂ', 'ﱃ', 'ﱄ'])
            Padding(
              padding: EdgeInsets.symmetric(horizontal: fontSize * 0.1),
              child: Text(
                glyph,
                style: TextStyle(
                  fontFamily: AppFonts.mushafPage1,
                  fontSize: fontSize * 0.95,
                  color: color,
                ),
              ),
            ),
        ],
      ),
      AyahLine(:final words, :final centered) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < words.length; i++) ...[
            // Gaps take the free width (justified) or a fixed space
            // (centred lines), and stay highlighted inside a selected ayah
            // so the selection reads as one band.
            if (i > 0)
              _gap(
                on: _isSelected(words[i - 1]) && _isSelected(words[i]),
                width: centered ? fontSize * 0.12 : null,
              ),
            _word(words[i], fontSize, color),
          ],
        ],
      ),
    };
  }

  bool _isSelected(MushafWord w) => selected.contains((w.surah, w.ayah));

  static final Color _highlight = AppColors.secondary.withValues(alpha: 0.3);

  Widget _gap({required bool on, double? width}) {
    final box = on
        ? ColoredBox(
            color: _highlight,
            child: SizedBox(width: width),
          )
        : SizedBox(width: width);
    return width == null ? Expanded(child: box) : box;
  }

  Widget _word(MushafWord w, double fontSize, Color color) {
    final on = _isSelected(w);
    final text = Text(
      w.glyph,
      style: TextStyle(fontFamily: family, fontSize: fontSize, color: color),
    );
    return GestureDetector(
      onTap: onAyahTap == null ? null : () => onAyahTap!(w.surah, w.ayah),
      onLongPress: onAyahLongPress == null
          ? null
          : () => onAyahLongPress!(w.surah, w.ayah),
      child: on
          ? DecoratedBox(
              decoration: BoxDecoration(color: _highlight),
              child: text,
            )
          : text,
    );
  }
}

/// Surah name (right) and juz (left) above the lines.
class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.surah, required this.juz});

  final int surah;
  final int juz;

  static const double height = 30;

  @override
  Widget build(BuildContext context) {
    final color = MushafFrame.goldOf(context);
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Text(
            String.fromCharCode(0xE000 + surah),
            style: TextStyle(
              fontFamily: AppFonts.surahNames,
              fontSize: 22,
              color: color,
            ),
          ),
          const Spacer(),
          Text(
            'الجزء ${convertToArabic('$juz')}',
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Page number in a small ornament between two fading lines.
class _PageNumber extends StatelessWidget {
  const _PageNumber({required this.page});

  final int page;

  static const double height = 30;

  @override
  Widget build(BuildContext context) {
    final gold = MushafFrame.goldOf(context);
    Widget line(bool start) => Container(
      width: 46,
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: start ? Alignment.centerLeft : Alignment.centerRight,
          end: start ? Alignment.centerRight : Alignment.centerLeft,
          colors: [gold.withValues(alpha: 0), gold.withValues(alpha: 0.8)],
        ),
      ),
    );
    return SizedBox(
      height: height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          line(false),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: gold.withValues(alpha: 0.8)),
            ),
            child: Text(
              convertToArabic('$page'),
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 14,
                height: 1.5,
                fontWeight: FontWeight.w700,
                color: context.palette.text,
              ),
            ),
          ),
          line(true),
        ],
      ),
    );
  }
}

/// Decorated title box at the start of a surah.
class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah, required this.height});

  final int surah;
  final double height;

  @override
  Widget build(BuildContext context) {
    final gold = context.isDarkTheme
        ? AppColors.secondaryLight
        : AppColors.secondaryDark;
    Widget ornament() => Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: height * 0.18,
        height: height * 0.18,
        decoration: BoxDecoration(border: Border.all(color: gold, width: 1.2)),
      ),
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: height * 0.1),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: gold.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(height * 0.2),
          border: Border.all(color: gold.withValues(alpha: 0.8), width: 1.2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2.5),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(height * 0.16),
              border: Border.all(color: gold.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                SizedBox(width: height * 0.3),
                ornament(),
                Expanded(
                  child: Center(
                    child: Text(
                      String.fromCharCode(0xE000 + surah),
                      style: TextStyle(
                        fontFamily: AppFonts.surahNames,
                        fontSize: height * 0.62,
                        height: 1,
                        color: context.palette.text,
                      ),
                    ),
                  ),
                ),
                ornament(),
                SizedBox(width: height * 0.3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ornamental border around the opening pages (Al-Fatiha, start of
/// Al-Baqarah), which the printed mushaf frames.
class _OpeningFrame extends StatelessWidget {
  const _OpeningFrame({required this.child});

  final Widget child;

  static const double _border = 1.5;

  /// Space the frame takes around the lines (padding + border).
  static const EdgeInsets inset = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 16,
  );

  @override
  Widget build(BuildContext context) {
    final gold = context.isDarkTheme
        ? AppColors.secondaryLight
        : AppColors.secondaryDark;
    return Container(
      padding: inset - const EdgeInsets.all(_border),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: gold.withValues(alpha: 0.7), width: _border),
      ),
      child: child,
    );
  }
}

/// Decorative mushaf border: a gold outer line, a tinted band with small
/// diamonds, an inner line, and eight-pointed stars at the corners.
class MushafFrame extends StatelessWidget {
  const MushafFrame({super.key, required this.child});

  final Widget child;

  /// Space the frame takes around its child.
  static const EdgeInsets inset = EdgeInsets.all(22);

  static Color goldOf(BuildContext context) => context.isDarkTheme
      ? AppColors.secondaryLight.withValues(alpha: 0.85)
      : AppColors.secondaryDark;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FramePainter(goldOf(context)),
      child: Padding(padding: inset, child: child),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.gold);

  final Color gold;

  static const double _band = 9;
  static const double _radius = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(1),
      const Radius.circular(_radius),
    );
    final band = outer.deflate(_band);
    final inner = band.deflate(3);
    Paint stroke(double w, double a) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = gold.withValues(alpha: a);

    canvas
      ..drawDRRect(outer, band, Paint()..color = gold.withValues(alpha: 0.1))
      ..drawRRect(outer, stroke(2, 0.9))
      ..drawRRect(band, stroke(1, 0.7))
      ..drawRRect(inner, stroke(0.6, 0.45));

    // Small diamonds along the middle of the band.
    final mid = outer.deflate(_band / 2).outerRect;
    final dot = Paint()..color = gold.withValues(alpha: 0.55);
    const step = 16.0;
    void diamonds(Offset a, Offset b) {
      final len = (b - a).distance;
      final n = (len / step).floor();
      if (n < 1) return;
      final gap = len / n;
      final dir = (b - a) / len;
      for (var i = 1; i < n; i++) {
        _diamond(canvas, a + dir * (gap * i), 2.2, dot);
      }
    }

    const c = _radius + 6; // keep clear of the corner stars
    diamonds(
      mid.topLeft + const Offset(c, 0),
      mid.topRight - const Offset(c, 0),
    );
    diamonds(
      mid.bottomLeft + const Offset(c, 0),
      mid.bottomRight - const Offset(c, 0),
    );
    diamonds(
      mid.topLeft + const Offset(0, c),
      mid.bottomLeft - const Offset(0, c),
    );
    diamonds(
      mid.topRight + const Offset(0, c),
      mid.bottomRight - const Offset(0, c),
    );

    // Eight-pointed stars at the corners of the band.
    final corner = band.outerRect.deflate(1);
    for (final p in [
      corner.topLeft,
      corner.topRight,
      corner.bottomLeft,
      corner.bottomRight,
    ]) {
      _star(canvas, p, 8, gold);
    }
  }

  static void _diamond(Canvas canvas, Offset c, double r, Paint paint) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + r, c.dy)
        ..lineTo(c.dx, c.dy + r)
        ..lineTo(c.dx - r, c.dy)
        ..close(),
      paint,
    );
  }

  static void _star(Canvas canvas, Offset c, double r, Color gold) {
    Path square(double angle) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = angle + i * math.pi / 2;
        final p = c + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
    }

    final star = Path.combine(
      PathOperation.union,
      square(0),
      square(math.pi / 4),
    );
    canvas
      ..drawPath(star, Paint()..color = gold.withValues(alpha: 0.25))
      ..drawPath(
        star,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = gold,
      )
      ..drawCircle(c, r * 0.28, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.gold != gold;
}
