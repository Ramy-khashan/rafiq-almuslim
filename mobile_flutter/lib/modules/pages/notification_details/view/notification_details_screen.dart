import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/quran_models.dart';
import '../../../../core/models/route_args.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/services/notification/notification_router.dart';
import '../../../../core/services/share/share_content.dart';
import '../../../../core/services/share/share_service.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/responsive.dart';

/// The full text of a tapped notification, with copy / share and one action
/// that fits its kind (open Surah Al-Kahf, the Qibla, or all azkar).
class NotificationDetailsScreen extends StatelessWidget {
  const NotificationDetailsScreen({
    super.key,
    required this.payload,
    this.onOpenAzkar,
  });

  final NotificationPayload payload;

  /// Switches the home shell to the azkar tab.
  final VoidCallback? onOpenAzkar;

  static const _kahfIndex = 17;

  FaIconData get _icon => switch (payload.kind) {
    NotificationKind.azkar => FontAwesomeIcons.handsPraying,
    NotificationKind.friday => FontAwesomeIcons.solidHeart,
    NotificationKind.kahf => FontAwesomeIcons.bookQuran,
    NotificationKind.prayer => FontAwesomeIcons.mosque,
    NotificationKind.pre => FontAwesomeIcons.solidBell,
    NotificationKind.wird => FontAwesomeIcons.bookOpenReader,
    NotificationKind.tarawih => FontAwesomeIcons.solidMoon,
    NotificationKind.occasion => FontAwesomeIcons.solidStar,
  };

  String get _label => switch (payload.kind) {
    NotificationKind.azkar => 'ذِكر',
    NotificationKind.friday || NotificationKind.kahf => 'تذكير الجمعة',
    NotificationKind.prayer || NotificationKind.pre => 'تنبيه الصلاة',
    NotificationKind.wird => 'الورد اليومي',
    NotificationKind.tarawih => 'رمضان',
    NotificationKind.occasion => 'المناسبات',
  };

  Future<void> _openKahf(BuildContext context) async {
    final surahs = await FullQuranModelLoader.loadAll();
    if (!context.mounted || surahs.length <= _kahfIndex) return;
    RouterHandler.navigate(
      context,
      AppRouterKeys.mushafReader,
      extra: MushafReaderArgs(surahs: surahs, index: _kahfIndex),
    );
  }

  /// The kind's action, or null when it has none.
  ({String label, FaIconData icon, VoidCallback onTap})? _action(
    BuildContext context,
  ) => switch (payload.kind) {
    NotificationKind.kahf => (
      label: 'اقرأ سورة الكهف',
      icon: FontAwesomeIcons.bookOpen,
      onTap: () => _openKahf(context),
    ),
    NotificationKind.prayer || NotificationKind.pre => (
      label: 'اتجاه القبلة',
      icon: FontAwesomeIcons.kaaba,
      onTap: () => RouterHandler.navigate(context, AppRouterKeys.qiblah),
    ),
    // These open their own screens instead (see the shell's tap listener).
    NotificationKind.wird ||
    NotificationKind.tarawih ||
    NotificationKind.occasion => null,
    NotificationKind.azkar || NotificationKind.friday =>
      onOpenAzkar == null
          ? null
          : (
              label: 'كل الأذكار',
              icon: FontAwesomeIcons.handsPraying,
              onTap: () {
                Navigator.of(context).pop();
                onOpenAzkar!();
              },
            ),
  };

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: payload.body));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ النص')));
  }

  void _share(BuildContext context) => ShareService.shareText(
    context,
    ShareContent(
      kind: ShareKind.zikr,
      text: payload.body,
      source: payload.title,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final action = _action(context);
    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: GradientAppBar(
        title: payload.title,
        leadingIconColor: context.isDarkTheme
            ? Colors.white
            : AppColors.primaryDark,
        titleStyle: TextStyle(
          color: context.isDarkTheme ? Colors.white : AppColors.primaryDark,
          fontWeight: FontWeight.w500,
          fontSize: 23.fontSize,
          fontFamily: AppFonts.kitab,
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: context.contentPadding(
            top: 20.height,
            bottom: 24.height,
            maxWidth: kMaxContentWidth,
          ),
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(
                20.width,
                22.height,
                20.width,
                24.height,
              ),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(22.radius),
                border: Border.all(
                  color: AppColors.secondary.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 56.radius,
                    height: 56.radius,
                    decoration: BoxDecoration(
                      color: palette.primaryBg,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: FaIcon(
                      _icon,
                      size: 22.radius,
                      color: palette.primary,
                    ),
                  ),
                  SizedBox(height: 10.height),
                  Text(
                    _label,
                    style: TextStyle(
                      fontFamily: AppFonts.kitab,
                      fontSize: 14.fontSize,
                      color: AppColors.secondaryDark,
                    ),
                  ),
                  SizedBox(height: 16.height),
                  SelectableText(
                    payload.body,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppFonts.kitab,
                      fontSize: 22.fontSize,
                      height: 1.9,
                      color: palette.text,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.height),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _copy(context),
                    icon: const Icon(PhosphorIconsRegular.copy),
                    label: const Text('نسخ'),
                  ),
                ),
                SizedBox(width: 12.width),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _share(context),
                    icon: const Icon(PhosphorIconsRegular.shareNetwork),
                    label: const Text('مشاركة'),
                  ),
                ),
              ],
            ),
            if (action != null) ...[
              SizedBox(height: 12.height),
              FilledButton.icon(
                onPressed: action.onTap,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: Size.fromHeight(52.radius),
                ),
                icon: FaIcon(action.icon, size: 18.radius),
                label: Text(
                  action.label,
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontSize: 17.fontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
