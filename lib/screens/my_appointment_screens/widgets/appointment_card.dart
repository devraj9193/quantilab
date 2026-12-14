import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';

class CommonAppointmentCard extends StatefulWidget {
  final String? clientName;
  final String? clientLogo;
  final String? auditorName;
  final String? appointmentType;
  final String? date;
  final String? duration;
  final bool isPast;
  final bool isCompleted;
  final VoidCallback? onTap;
  final Widget? bottomAction;

  const CommonAppointmentCard({
    super.key,
    this.clientName,
    this.clientLogo,
    this.auditorName,
    this.appointmentType,
    this.date,
    this.duration,
    this.isPast = false,
    this.isCompleted = false,
    this.onTap,
    this.bottomAction,
  });

  @override
  State<CommonAppointmentCard> createState() =>
      _CommonAppointmentCardState();
}

class _CommonAppointmentCardState extends State<CommonAppointmentCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() => _isHovered = true);
      },
      onExit: (_) {
        setState(() => _isHovered = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        margin: EdgeInsets.only(bottom: 1.5.h),
        transform: Matrix4.translationValues(
          0,
          _isHovered ? -3 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _isHovered
                ? primaryColor.withAlpha(
              AlphaHelper.fromOpacity(0.25),
            )
                : borderColor,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withAlpha(
                AlphaHelper.fromOpacity(
                  _isHovered ? 0.10 : 0.045,
                ),
              ),
              blurRadius: _isHovered ? 24 : 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: widget.onTap,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(
                    MediaQuery.of(context).size.width < 600
                        ? 4.w
                        : 22,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildClientLogo(),

                      SizedBox(width: 1.5.w),

                      Expanded(
                        child: _buildClientDetails(),
                      ),

                      if (widget.isPast)
                        _buildPastChip(),
                    ],
                  ),
                ),

                _buildInfoSection(),

                if (widget.bottomAction != null)
                  widget.bottomAction!,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClientLogo() {
    return Container(
      width: 55,
      height: 55,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: primaryColor.withAlpha(
          AlphaHelper.fromOpacity(0.07),
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: ThumbnailView(
        context: context,
        imageUrl: widget.clientLogo ?? '',
        height: 6.h,
      ),
      ),
    );
  }

  Widget _buildClientDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.clientName ?? 'Unknown Client',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: fontSize14,
            fontFamily: fontBold,
            color: gBlackColor,
          ),
        ),

        SizedBox(height: 0.6.h),

        if (widget.auditorName != null &&
            widget.auditorName!.isNotEmpty)
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 16,
                color: gHintTextColor,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  widget.auditorName!,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSize10,
                    fontFamily: fontBook,
                    color: gHintTextColor,
                  ),
                ),
              ),
            ],
          ),

        if (widget.appointmentType != null &&
            widget.appointmentType!.isNotEmpty) ...[
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Icon(
                Icons.assignment_outlined,
                size: 15,
                color: primaryColor,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  widget.appointmentType!,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSize10,
                    fontFamily: fontMedium,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildPastChip() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: secondaryColor.withAlpha(
          AlphaHelper.fromOpacity(0.10),
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 14,
            color: secondaryColor,
          ),
          const SizedBox(width: 4),
          Text(
            'Past',
            style: TextStyle(
              fontSize: fontSize09,
              fontFamily: fontMedium,
              color: secondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    final isMobile =
        MediaQuery.of(context).size.width < 600;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 4.w : 22,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF5FAFA),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(
            widget.bottomAction == null ? 18 : 0,
          ),
          bottomRight: Radius.circular(
            widget.bottomAction == null ? 18 : 0,
          ),
        ),
      ),
      child: isMobile
          ? Column(
        children: [
          _infoItem(
            Icons.calendar_month_rounded,
            'Date',
            widget.date,
          ),
          SizedBox(height: 1.h),
          _infoItem(
            Icons.access_time_rounded,
            'Duration',
            widget.duration,
          ),
        ],
      )
          : Row(
        children: [
          Expanded(
            child: _infoItem(
              Icons.calendar_month_rounded,
              'Date',
              widget.date,
            ),
          ),
          _divider(),
          Expanded(
            child: _infoItem(
              Icons.access_time_rounded,
              'Duration',
              widget.duration,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoItem(
      IconData icon,
      String title,
      String? value,
      ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primaryColor.withAlpha(
              AlphaHelper.fromOpacity(0.08),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 17,
            color: primaryColor,
          ),
        ),

        const SizedBox(width: 9),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: fontSize09,
                  fontFamily: fontBook,
                  color: gHintTextColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value?.isNotEmpty == true
                    ? value!
                    : '-',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize11,
                  fontFamily: fontMedium,
                  color: gBlackColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      height: 32,
      width: 1,
      margin: EdgeInsets.symmetric(horizontal: 1.w),
      color: borderColor,
    );
  }
}