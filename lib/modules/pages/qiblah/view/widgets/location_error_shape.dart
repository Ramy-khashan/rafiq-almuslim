import 'package:flutter/material.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/functions/responsive.dart';

class LocationErrorWidget extends StatelessWidget {
  final String? error;
  final Future<void> Function()? callback;
  final String buttonLabel;

  const LocationErrorWidget({
    super.key,
    this.error,
    this.callback,
    this.buttonLabel = 'إعادة المحاولة',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.location_off,
              size: 120.radius,
              color: AppColors.primary,
            ),
            SizedBox(height: 24.height),
            Text(
              error ?? 'خطأ في الموقع',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.palette.text,
                fontWeight: FontWeight.bold,
                fontSize: 16.fontSize,
              ),
            ),
            SizedBox(height: 24.height),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              label: Text(buttonLabel),
              onPressed: callback,
            ),
          ],
        ),
      ),
    );
  }
}
