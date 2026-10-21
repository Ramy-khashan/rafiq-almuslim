import 'package:flutter/material.dart';
import 'package:quran_app/core/utils/constant/app_colors.dart';

/// Yes/no dialog; resolves to true only when the user confirms.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  String confirmLabel = 'حذف',
  String cancelLabel = 'إلغاء',
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel,style: TextStyle(color: AppColors.error),),
        ),
      ],
    ),
  );
  return ok == true;
}
