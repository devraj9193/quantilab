import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controllers/models/auth_models/login_model.dart';
import '../../../controllers/providers/auth_provider.dart';
import '../../../utils/app_config.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/button_widget.dart';

class LogoutScreen extends StatefulWidget {
  final UserDetails? userDetails;

  const LogoutScreen({super.key, this.userDetails});

  @override
  State<LogoutScreen> createState() => _LogoutScreenState();
}

class _LogoutScreenState extends State<LogoutScreen> {
  final pref = AppConfig().preferences;

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 5.w : 20, vertical: 4.h),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          return Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: Transform.scale(scale: 0.90 + (0.10 * value), child: child),
          );
        },
        child: Container(
          width: responsive.isMobile ? 90.w : 420,
          padding: EdgeInsets.symmetric(
              horizontal: responsive.isMobile ? 6.w : 35, vertical: 4.h),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.15)),
            ),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.10)),
                blurRadius: 30,
                spreadRadius: 2,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ==========================
              // LOGO
              // ==========================
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.90, end: 1.0),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, scale, child) {
                  final opacity = ((scale - 0.90) / 0.10).clamp(0.0, 1.0);

                  return Opacity(
                    opacity: opacity,
                    child: Transform.scale(scale: scale, child: child),
                  );
                },
                child: Image.asset(
                  "assets/images/logo1.png",
                  height: 10.h,
                ),
              ),

              SizedBox(height: 3.h),

              // ==========================
              // GREETING
              // ==========================
              Text(
                'Hi ${widget.userDetails?.name ?? ''} 👋',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: fontSize16,
                  fontFamily: fontBold,
                  color: primaryColor,
                ),
              ),

              SizedBox(height: 1.h),

              // ==========================
              // MESSAGE
              // ==========================
              Text(
                'Are you sure you want to log out from My App?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: fontSize11,
                  fontFamily: fontBook,
                  color: gHintTextColor,
                ),
              ),

              SizedBox(height: 3.h),

              // ==========================
              // LOGOUT ICON
              // ==========================
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, 8 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        primaryColor.withAlpha(AlphaHelper.fromOpacity(0.08)),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: primaryColor
                            .withAlpha(AlphaHelper.fromOpacity(0.12))),
                  ),
                  child: Icon(
                    Icons.logout_rounded,
                    color: primaryColor,
                    size: 26,
                  ),
                ),
              ),

              SizedBox(height: 3.h),

              // ==========================
              // BUTTONS
              // ==========================
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, 8 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ==========================
                    // NO
                    // ==========================
                    Expanded(
                      child: ButtonWidget(
                        text: "No",
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        color: gBgColor,
                        borderClr: borderColor,
                        textColor: gBlackColor,
                      ),
                    ),

                    SizedBox(width: 2.w),

                    // ==========================
                    // YES
                    // ==========================
                    Expanded(
                      child: ButtonWidget(
                        text: "Yes",
                        onPressed: () {
                          Provider.of<AuthProvider>(context, listen: false)
                              .logout(context);
                        },
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
