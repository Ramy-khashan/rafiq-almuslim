import 'dart:math' show pi, min;

import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/components/loading_item.dart';
import '../../../../../core/models/color_model.dart';

/// Compass dial + qiblah needle, sized to the space available. Only the
/// rotating dial rebuilds on sensor events.
class QiblahCompass extends StatefulWidget {
  const QiblahCompass({super.key});

  @override
  State<QiblahCompass> createState() => _QiblahCompassState();
}

class _QiblahCompassState extends State<QiblahCompass> {
  // Created once: the support check and the parsed SVG widgets.
  final Future<bool?> _deviceSupport =
      FlutterQiblah.androidDeviceSensorSupport();
  final Widget _compassSvg = SvgPicture.asset('assets/images/compass.svg');
  final Widget _needleSvg = SvgPicture.asset(
    'assets/images/needle.svg',
    fit: BoxFit.contain,
    alignment: Alignment.center,
  );

  Widget _message(BuildContext context, String text) => Center(
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(color: context.palette.text),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool?>(
      future: _deviceSupport,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingItem();
        }
        if (snapshot.hasError) {
          return _message(context, 'تعذّر قراءة مستشعرات الجهاز');
        }
        if (snapshot.data != true) {
          return _message(context, 'هذه الميزة غير متاحة على هذا الجهاز');
        }
        return LayoutBuilder(
          builder: (context, c) {
            final size = min(c.maxWidth, c.maxHeight).clamp(0.0, 520.0);
            return Center(
              child: SizedBox.square(
                dimension: size,
                child: RepaintBoundary(
                  child: StreamBuilder<QiblahDirection>(
                    stream: FlutterQiblah.qiblahStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return _message(context, 'تعذّر قراءة اتجاه القبلة');
                      }
                      final q = snapshot.data;
                      if (q == null) return const LoadingItem();
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          Transform.rotate(
                            angle: q.direction * (pi / 180) * -1,
                            child: _compassSvg,
                          ),
                          SizedBox(
                            height: size * 0.85,
                            child: Transform.rotate(
                              angle: q.qiblah * (pi / 180) * -1,
                              child: _needleSvg,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
