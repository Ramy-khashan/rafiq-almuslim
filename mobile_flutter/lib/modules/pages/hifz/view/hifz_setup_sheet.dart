import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/models/color_model.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/constant/storage_key.dart';
import '../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/shared_preferance_utils.dart';
import '../model/hifz_models.dart';

/// Asks what to memorize (ayah range, repetitions, pause, reciter) and
/// returns the settings, or null when dismissed. The choices other than the
/// range are remembered for next time.
Future<HifzSettings?> showHifzSetupSheet(
  BuildContext context, {
  required String surahName,
  required int ayahCount,
}) {
  return showModalBottomSheet<HifzSettings>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.radius)),
    ),
    builder: (_) => _HifzSetupSheet(
      surahName: surahName,
      initial: HifzSettings.forSurah(
        ayahCount,
        PreferenceUtils.getString(StorageKey.hifzSettings),
      ),
      ayahCount: ayahCount,
    ),
  );
}

class _HifzSetupSheet extends StatefulWidget {
  const _HifzSetupSheet({
    required this.surahName,
    required this.initial,
    required this.ayahCount,
  });

  final String surahName;
  final HifzSettings initial;
  final int ayahCount;

  @override
  State<_HifzSetupSheet> createState() => _HifzSetupSheetState();
}

class _HifzSetupSheetState extends State<_HifzSetupSheet> {
  late HifzSettings s = widget.initial;

  String _n(int n) => convertToArabic('$n');

  void _start() {
    PreferenceUtils.setString(StorageKey.hifzSettings, s.encodePrefs());
    Navigator.of(context).pop(s);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = TextStyle(
      fontFamily: AppFonts.kitab,
      fontSize: 16.fontSize,
      fontWeight: FontWeight.w700,
      color: palette.text,
    );
    Widget section(String title, Widget child) => Padding(
      padding: EdgeInsets.only(top: 18.height),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: label),
          SizedBox(height: 8.height),
          child,
        ],
      ),
    );
    Widget chips<T>(
      List<T> values,
      T selected,
      String Function(T) text,
      void Function(T) onTap,
    ) {
      return Wrap(
        spacing: 8.width,
        runSpacing: 8.height,
        children: [
          for (final v in values)
            ChoiceChip(
              label: Text(text(v)),
              selected: v == selected,
              onSelected: (_) => setState(() => onTap(v)),
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                fontFamily: AppFonts.kitab,
                color: v == selected ? Colors.white : palette.text,
              ),
              showCheckmark: false,
            ),
        ],
      );
    }

    Widget ayahPicker(
      String title,
      int value,
      int min,
      void Function(int) set,
    ) {
      return Expanded(
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: title,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14.radius),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 12.width),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              isExpanded: true,
              value: value,
              menuMaxHeight: 320.height,
              items: [
                for (var a = min; a <= widget.ayahCount; a++)
                  DropdownMenuItem(value: a, child: Text('الآية ${_n(a)}')),
              ],
              onChanged: (v) => v == null ? null : setState(() => set(v)),
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20.width, 12.height, 20.width, 20.height),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44.width,
              height: 4.height,
              decoration: BoxDecoration(
                color: palette.divider,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          SizedBox(height: 14.height),
          Text(
            'وضع الحفظ • ${widget.surahName}',
            textAlign: TextAlign.center,
            style: label.copyWith(fontSize: 20.fontSize),
          ),
          SizedBox(height: 4.height),
          Text(
            'تتكرر كل آية حتى تحفظها، ثم تنتقل إلى الآية التي تليها',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 14.fontSize,
              color: palette.textSub,
            ),
          ),
          section(
            'الآيات',
            Row(
              children: [
                ayahPicker('من', s.from, 1, (v) {
                  s = s.copyWith(from: v, to: v > s.to ? v : s.to);
                }),
                SizedBox(width: 12.width),
                ayahPicker('إلى', s.to, s.from, (v) => s = s.copyWith(to: v)),
              ],
            ),
          ),
          section(
            'تكرار كل آية',
            chips(
              HifzSettings.ayahRepeatChoices,
              s.ayahRepeat,
              (v) => v == 1 ? 'مرة واحدة' : '${_n(v)} مرات',
              (v) => s = s.copyWith(ayahRepeat: v),
            ),
          ),
          section(
            'تكرار المقطع كله',
            chips(
              HifzSettings.rangeRepeatChoices,
              s.rangeRepeat,
              (v) => v == HifzSettings.continuous
                  ? 'مستمر'
                  : v == 1
                  ? 'مرة واحدة'
                  : '${_n(v)} مرات',
              (v) => s = s.copyWith(rangeRepeat: v),
            ),
          ),
          section(
            'وقفة بعد كل تلاوة (للترديد)',
            chips(
              HifzSettings.gapChoices,
              s.gapSeconds,
              (v) => v == 0 ? 'بدون' : '${_n(v)} ثوانٍ',
              (v) => s = s.copyWith(gapSeconds: v),
            ),
          ),
          section(
            'القارئ',
            RadioGroup<HifzReciter>(
              groupValue: s.reciter,
              onChanged: (v) =>
                  v == null ? null : setState(() => s = s.copyWith(reciter: v)),
              child: Column(
                children: [
                  for (final r in HifzReciter.values)
                    RadioListTile<HifzReciter>(
                      value: r,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.primary,
                      title: Text(
                        r.label,
                        style: TextStyle(
                          fontFamily: AppFonts.kitab,
                          fontSize: 16.fontSize,
                          color: palette.text,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: 18.height),
          FilledButton.icon(
            onPressed: _start,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: Size.fromHeight(52.radius),
            ),
            icon: const Icon(PhosphorIconsFill.play),
            label: Text(
              'ابدأ الحفظ',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 18.fontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
