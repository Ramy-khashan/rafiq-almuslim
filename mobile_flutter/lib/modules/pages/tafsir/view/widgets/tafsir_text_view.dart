import 'package:flutter/material.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/functions/tafsir_text.dart';

/// Tafsir text with the source's bold passages (quoted ayahs and hadith) in
/// the primary colour. Shows [emptyText] when the book has nothing.
class TafsirTextView extends StatelessWidget {
  const TafsirTextView({
    super.key,
    required this.html,
    required this.style,
    this.emptyText = 'لا يوجد تفسير لهذه الآية في هذا الكتاب، جرّب كتابًا آخر',
  });

  final String html;
  final TextStyle style;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final runs = parseTafsirHtml(html);
    if (runs.isEmpty) {
      return Text(
        emptyText,
        textAlign: TextAlign.center,
        style: style.copyWith(color: palette.textSub),
      );
    }
    return SelectableText.rich(
      TextSpan(
        style: style,
        children: [
          for (final r in runs)
            TextSpan(
              text: r.text,
              style: r.bold
                  ? TextStyle(
                      fontWeight: FontWeight.w700,
                      color: palette.primary,
                    )
                  : null,
            ),
        ],
      ),
      textAlign: TextAlign.justify,
    );
  }
}
