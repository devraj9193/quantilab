import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'constants.dart';

class AppConfig {
  static AppConfig? instance;
  factory AppConfig() => instance ??= AppConfig._();
  AppConfig._();

  SharedPreferences? preferences;

  static String networkErrorText =
      "No Internet. Please Check Your Network Connection";
  static String oopsMessage = "OOps ! Something went wrong.";

  showSnackBar(BuildContext context, String message,
      {int? duration,
      bool? isError,
      SnackBarAction? action,
      double? bottomPadding}) {
    final overlay = Overlay.of(context, rootOverlay: true);

    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          left: 10,
          right: 10,
          bottom: bottomPadding ?? 10,
          child: Material(
            color: Colors.transparent,
            child: SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: (isError == null || isError == false)
                      ? primaryColor
                      : gSecondaryColor.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        message,
                        style: const TextStyle(color: gWhiteColor),
                      ),
                    ),
                    if (action != null) ...[const SizedBox(width: 8), action],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(overlayEntry);

    Future.delayed(
      Duration(seconds: duration ?? 3),
      () {
        if (overlayEntry.mounted) {
          overlayEntry.remove();
        }
      },
    );
  }
}
