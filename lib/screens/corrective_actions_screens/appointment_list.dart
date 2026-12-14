import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../controllers/models/corrective_actions_model/corrective_actions_appointments_model.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../widgets/common_empty_state.dart';
import 'category_screen.dart';

class CorrectiveActionsAppointmentList extends StatelessWidget {
  final List<NcAppointments> appointments;
  final bool isCompleted;

  const CorrectiveActionsAppointmentList({
    super.key,
    required this.appointments,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return CommonEmptyState(
        icon: isCompleted ? Icons.task_alt_rounded : Icons.assignment_outlined,
        title: isCompleted
            ? 'No Completed Corrective Actions'
            : 'No Pending Corrective Actions',
        subText: isCompleted
            ? 'Completed corrective actions will appear here.'
            : 'Pending corrective actions will appear here.',
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(1.5.w, 2.h, 1.5.w, 3.h),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        return _AnimatedAppointmentCard(
          appointment: appointments[index],
          index: index,
          isCompleted: isCompleted,
        );
      },
    );
  }
}

class _AnimatedAppointmentCard extends StatefulWidget {
  final NcAppointments appointment;
  final int index;
  final bool isCompleted;

  const _AnimatedAppointmentCard({
    required this.appointment,
    required this.index,
    required this.isCompleted,
  });

  @override
  State<_AnimatedAppointmentCard> createState() =>
      _AnimatedAppointmentCardState();
}

class _AnimatedAppointmentCardState extends State<_AnimatedAppointmentCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    Future.delayed(
      Duration(milliseconds: widget.index * 70),
      () {
        if (mounted) {
          _controller.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appointment = widget.appointment;
    final client = appointment.client;
    final progress = appointment.ncProgress;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: MouseRegion(
          onEnter: (_) {
            setState(() => _isHovered = true);
          },
          onExit: (_) {
            setState(() => _isHovered = false);
          },
          child: InkWell(
            onTap: () {
              NavigationHelper.push(context,
                  CorrectiveActionsCategoryScreen(appointment: appointment));
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              margin: EdgeInsets.only(bottom: 1.5.h),
              transform: Matrix4.translationValues(
                0,
                _isHovered ? -3 : 0,
                0,
              ),
              decoration: BoxDecoration(
                color: gWhiteColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _isHovered
                      ? primaryColor.withValues(alpha: 0.35)
                      : Colors.grey.shade200,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: _isHovered ? 0.10 : 0.045,
                    ),
                    blurRadius: _isHovered ? 18 : 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(1.3.w),
                child: Column(
                  children: [
                    _buildHeader(appointment, client),
                    SizedBox(height: 1.5.h),
                    _buildDetails(appointment),
                    SizedBox(height: 1.5.h),
                    _buildProgress(progress),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(NcAppointments appointment, Client? client) {
    return Row(
      children: [
        Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.business_center_outlined,
            color: primaryColor,
            size: 22,
          ),
        ),
        SizedBox(width: 1.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                client?.name ?? 'Unknown Client',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5.dp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 0.4.h),
              Row(
                children: [
                  Icon(
                    Icons.badge_outlined,
                    size: 13.dp,
                    color: Colors.grey.shade600,
                  ),
                  SizedBox(width: 0.4.w),
                  Flexible(
                    child: Text(
                      client?.clientCode ?? 'N/A',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5.dp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _buildStatusChip(appointment.status),
      ],
    );
  }

  Widget _buildStatusChip(String? status) {
    final bool completed = widget.isCompleted;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 1.w,
        vertical: 0.6.h,
      ),
      decoration: BoxDecoration(
        color: completed
            ? Colors.green.withValues(alpha: 0.09)
            : Colors.orange.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            completed ? Icons.check_circle_outline : Icons.pending_outlined,
            size: 13.dp,
            color: completed ? Colors.green.shade700 : Colors.orange.shade700,
          ),
          SizedBox(width: 0.4.w),
          Text(
            completed ? 'Completed' : 'Pending',
            style: TextStyle(
              fontSize: 8.5.dp,
              fontWeight: FontWeight.w600,
              color: completed ? Colors.green.shade700 : Colors.orange.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetails(NcAppointments appointment) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 1.w,
        vertical: 1.2.h,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildInfoItem(
              Icons.calendar_today_outlined,
              'Date',
              appointment.date ?? 'N/A',
            ),
          ),
          _buildDivider(),
          Expanded(
            child: _buildInfoItem(
              Icons.fact_check_outlined,
              'Checklist',
              appointment.checklist ?? 'N/A',
            ),
          ),
          _buildDivider(),
          Expanded(
            child: _buildInfoItem(
              Icons.timer_outlined,
              'Duration',
              appointment.auditDuration ?? 'N/A',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String title, String value) {
    return Row(
      children: [
        SizedBox(width: 0.8.w),
        Icon(
          icon,
          size: 15.dp,
          color: primaryColor,
        ),
        SizedBox(width: 0.6.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 8.5.dp,
                  color: Colors.grey.shade500,
                ),
              ),
              SizedBox(height: 0.25.h),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5.dp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(height: 30, width: 1, color: Colors.grey.shade200);
  }

  Widget _buildProgress(NcProgress? progress) {
    return Row(
      children: [
        Expanded(
          child: _buildProgressItem(
            'Approved',
            progress?.approved ?? '0',
            Icons.check_circle_outline,
            Colors.green,
          ),
        ),
        Expanded(
          child: _buildProgressItem(
            'Pending',
            progress?.pending ?? '0',
            Icons.pending_actions_outlined,
            Colors.orange,
          ),
        ),
        Expanded(
          child: _buildProgressItem(
            'Rejected',
            progress?.rejected ?? '0',
            Icons.cancel_outlined,
            Colors.redAccent,
          ),
        ),
        Expanded(
          child: _buildProgressItem(
            'Not Submitted',
            progress?.notSubmitted ?? '0',
            Icons.remove_circle_outline,
            Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressItem(
      String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14.dp,
          color: color,
        ),
        SizedBox(width: 0.5.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 11.dp,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 7.8.dp,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
