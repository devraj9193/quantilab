import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controllers/models/auth_models/login_model.dart';
import '../../../utils/constants.dart';
import '../../../utils/responsive_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import 'logout_screens/logout_screen.dart';

class ProfileScreen extends StatefulWidget {
  final UserDetails? userDetails;

  const ProfileScreen({super.key, this.userDetails});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    _fadeAnimation = CurvedAnimation(
        parent: _animationController, curve: Curves.easeOutCubic);

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final user = widget.userDetails;

    return Container(
      color: gBgColor,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: 3.h,
          left: responsive.isMobile ? 4.w : 5.w,
          right: responsive.isMobile ? 4.w : 5.w,
          bottom: 4.h,
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              children: [
                _buildProfileHeader(user, responsive),
                SizedBox(height: 2.5.h),
                _buildPersonalInfo(user, responsive),
                SizedBox(height: 2.h),
                _buildLogoutButton(responsive),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // PROFILE HEADER
  // ============================================================

  Widget _buildProfileHeader(UserDetails? user, ResponsiveHelper responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: responsive.isMobile ? 3.h : 4.h,
        bottom: responsive.isMobile ? 3.h : 4.h,
        left: 20,
        right: 20,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryColor, primaryColor.withValues(alpha: 0.72)],
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.20),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          // Decorative circles
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer animated circle
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.85, end: 1.0),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.elasticOut,
                builder: (context, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Container(
                  width: responsive.isMobile ? 112 : 126,
                  height: responsive.isMobile ? 112 : 126,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 2,
                    ),
                  ),
                ),
              ),

              // Avatar
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 850),
                curve: Curves.elasticOut,
                builder: (context, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          primaryColor.withAlpha(AlphaHelper.fromOpacity(0.25)),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor
                            .withAlpha(AlphaHelper.fromOpacity(0.15)),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: ThumbnailView(
                      context: context,
                      imageUrl: widget.userDetails?.profileImg,
                      fileName: widget.userDetails?.name,
                      width: responsive.isMobile ? 100 : 120,
                      height: responsive.isMobile ? 100 : 120,
                      borderRadius: 60,
                      fit: BoxFit.cover,
                      enablePreview: true,
                      lazyLoad: false,
                    ),
                  ),
                ),
              ),

              // Online indicator
              Positioned(
                right: responsive.isMobile ? 22 : 30,
                bottom: 5,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Transform.scale(scale: value, child: child);
                  },
                  child: Container(
                    width: 23,
                    height: 23,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          Text(
            user?.name ?? "User",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: responsive.isMobile ? fontSize18 : fontSize20,
              fontFamily: fontBold,
            ),
          ),

          SizedBox(height: 0.7.h),

          Text(
            user?.email ?? "",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: fontSize11,
              fontFamily: fontBook,
            ),
          ),

          SizedBox(height: 1.8.h),

          // Account status
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_rounded,
                  color: Colors.white,
                  size: 17,
                ),
                const SizedBox(width: 7),
                Text(
                  "Active Account",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: fontSize10,
                    fontFamily: fontMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PERSONAL INFORMATION
  // ============================================================

  Widget _buildPersonalInfo(
    UserDetails? user,
    ResponsiveHelper responsive,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        responsive.isMobile ? 18 : 24,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: primaryColor,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Personal Information",
                      style: TextStyle(
                        fontSize: fontSize15,
                        fontFamily: fontBold,
                        color: gBlackColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "Your account details",
                      style: TextStyle(
                        fontSize: fontSize10,
                        fontFamily: fontBook,
                        color: gHintTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                "v.1.0.5",
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: fontSize07,
                  color: gHintTextColor,
                ),
              ),
            ],
          ),

          SizedBox(height: 2.5.h),

          // Email
          _buildInfoItem(
            icon: Icons.email_outlined,
            title: "Email Address",
            value: user?.email,
            iconColor: Colors.blue,
          ),

          const SizedBox(height: 13),

          // Phone
          _buildInfoItem(
            icon: Icons.phone_outlined,
            title: "Phone Number",
            value: _phoneNumber(user),
            iconColor: Colors.green,
          ),

          const SizedBox(height: 13),

          // Gender
          _buildInfoItem(
            icon: getGenderIcon(user?.gender),
            title: "Gender",
            value: user?.gender,
            iconColor: Colors.deepPurple,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INFO ITEM
  // ============================================================

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String? value,
    required Color iconColor,
  }) {
    if (!_isValid(value)) {
      return const SizedBox.shrink();
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, valueAnimation, child) {
        return Opacity(
          opacity: valueAnimation,
          child: Transform.translate(
            offset: Offset(
              15 * (1 - valueAnimation),
              0,
            ),
            child: child,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 21,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: fontSize09,
                      fontFamily: fontBook,
                      color: gHintTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontSize12,
                      fontFamily: fontMedium,
                      color: gBlackColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.lock_outline_rounded,
              size: 16,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Widget _buildLogoutButton(
    ResponsiveHelper responsive,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              0,
              15 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            showDialog(
              context: context,
              barrierDismissible: true,
              barrierColor: Colors.black54,
              animationStyle: AnimationStyle(
                curve: Curves.easeOutBack,
                reverseCurve: Curves.easeInCubic,
                duration: const Duration(milliseconds: 500),
                reverseDuration: const Duration(milliseconds: 350),
              ),
              builder: (context) {
                return LogoutScreen(
                  userDetails: widget.userDetails,
                );
              },
            );
          },
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: responsive.isMobile ? 16 : 20,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.055),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.red.withValues(alpha: 0.14),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Colors.red,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Logout",
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: fontSize13,
                          fontFamily: fontBold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "Sign out securely from your account",
                        style: TextStyle(
                          color: gHintTextColor,
                          fontSize: fontSize10,
                          fontFamily: fontBook,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Colors.red,
                    size: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isValid(String? value) {
    return value != null &&
        value.trim().isNotEmpty &&
        value.trim().toLowerCase() != "null";
  }

  String? _phoneNumber(UserDetails? user) {
    if (!_isValid(user?.phone)) {
      return null;
    }

    final countryCode = user?.countryCode ?? "";

    return "$countryCode ${user!.phone!}".trim();
  }

  IconData getGenderIcon(String? gender) {
    switch (gender?.toLowerCase()) {
      case 'male':
        return Icons.male_rounded;

      case 'female':
        return Icons.female_rounded;

      case 'other':
        return Icons.transgender_rounded;

      default:
        return Icons.help_outline_rounded;
    }
  }
}
