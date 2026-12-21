import 'dart:math' as math;
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:flutter/material.dart';

import '../../models/color_model.dart';
import '../../services/share/share_content.dart';
import '../../services/share/share_service.dart';
import '../../utils/constant/app_colors.dart';
import '../../utils/constant/app_fonts.dart';
import '../../utils/constant/storage_key.dart';
import '../../utils/functions/responsive.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import 'share_card.dart';

/// Preview of the share image with a colour picker, then share it as an
/// image or as plain text.
Future<void> showShareSheet(BuildContext context, ShareContent content) =>
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.palette.card,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: BoxConstraints(
        maxWidth: kMaxContentWidth,
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      builder: (_) => _ShareSheet(content: content),
    );

/// App-bar style share icon used next to ayahs, hadiths and azkar.
class ShareIconButton extends StatelessWidget {
  const ShareIconButton({super.key, required this.onPressed, this.color});

  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'مشاركة',
      onPressed: onPressed,
      icon: Icon(
        PhosphorIconsRegular.shareNetwork,
        size: 22.radius,
        color: color ?? AppColors.primary,
      ),
    );
  }
}

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.content});

  final ShareContent content;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  final _cardKey = GlobalKey();
  late ShareCardTheme _theme = ShareCardTheme.values.firstWhere(
    (t) => t.name == PreferenceUtils.getString(StorageKey.shareCardTheme),
    orElse: () => ShareCardTheme.emerald,
  );
  bool _busy = false;

  void _pick(ShareCardTheme theme) {
    setState(() => _theme = theme);
    PreferenceUtils.setString(StorageKey.shareCardTheme, theme.name);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّرت المشاركة، حاول مرة أخرى')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final long = widget.content.text.length > 900;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.width, 0, 16.width, 12.height),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'مشاركة ${widget.content.kind.label}',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 20.fontSize,
                fontWeight: FontWeight.w700,
                color: palette.text,
              ),
            ),
            SizedBox(height: 12.height),
            Flexible(child: _preview()),
            SizedBox(height: 14.height),
            _ThemePicker(selected: _theme, onPick: _pick),
            if (long) ...[
              SizedBox(height: 8.height),
              Text(
                'النص طويل، قد تفضّل مشاركته كنص',
                style: TextStyle(fontSize: 12.fontSize, color: palette.textSub),
              ),
            ],
            SizedBox(height: 14.height),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Builder(
                    builder: (btn) => FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(vertical: 13.height),
                      ),
                      onPressed: _busy
                          ? null
                          : () => _run(
                              () => ShareService.shareImage(btn, _cardKey),
                            ),
                      icon: _busy
                          ? SizedBox.square(
                              dimension: 18.radius,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(PhosphorIconsRegular.image),
                      label: const Text(
                        'مشاركة كصورة',
                        style: TextStyle(fontFamily: AppFonts.kitab),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.width),
                Expanded(
                  flex: 2,
                  child: Builder(
                    builder: (btn) => OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: EdgeInsets.symmetric(vertical: 13.height),
                      ),
                      onPressed: _busy
                          ? null
                          : () => _run(
                              () => ShareService.shareText(btn, widget.content),
                            ),
                      icon: const Icon(PhosphorIconsRegular.textAa),
                      label: const Text(
                        'كنص',
                        style: TextStyle(fontFamily: AppFonts.kitab),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The card scaled to fit; a 9:16 card shows whole, a taller one scrolls.
  Widget _preview() => LayoutBuilder(
    builder: (context, c) {
      final width = math.min(
        c.maxWidth,
        c.maxHeight.isFinite ? c.maxHeight * 9 / 16 : c.maxWidth,
      );
      return SingleChildScrollView(
        child: Center(
          child: Container(
            width: width,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.fitWidth,
              child: RepaintBoundary(
                key: _cardKey,
                child: ShareCard(content: widget.content, theme: _theme),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker({required this.selected, required this.onPick});

  final ShareCardTheme selected;
  final ValueChanged<ShareCardTheme> onPick;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final t in ShareCardTheme.values)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.width),
            child: InkWell(
              onTap: () => onPick(t),
              borderRadius: BorderRadius.circular(30),
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 38.radius,
                    height: 38.radius,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: t.colors),
                      border: Border.all(
                        color: t == selected
                            ? AppColors.secondary
                            : context.palette.divider,
                        width: t == selected ? 3 : 1,
                      ),
                    ),
                    child: t == selected
                        ? Icon(
                            PhosphorIconsBold.check,
                            size: 18.radius,
                            color: t.accent,
                          )
                        : null,
                  ),
                  SizedBox(height: 4.height),
                  Text(
                    t.label,
                    style: TextStyle(
                      fontFamily: AppFonts.kitab,
                      fontSize: 13.fontSize,
                      color: context.palette.textSub,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
