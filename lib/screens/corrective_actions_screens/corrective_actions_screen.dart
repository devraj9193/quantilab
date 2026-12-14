import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../controllers/providers/corrective_actions_provider.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/loading_indicator.dart';
import '../my_appointment_screens/my_appointments.dart';
import 'appointment_list.dart';

class CorrectiveActionsScreen extends StatefulWidget {
  final int initialIndex;
  final UserDetails? userDetails;
  const CorrectiveActionsScreen(
      {super.key, required this.initialIndex, this.userDetails});

  @override
  State<CorrectiveActionsScreen> createState() =>
      _CorrectiveActionsScreenState();
}

class _CorrectiveActionsScreenState extends State<CorrectiveActionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> statuses = ['pending', "Completed"];
  String selectedStatus = "pending";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CorrectiveActionsProvider>(context, listen: false)
          .fetchAppointments(context);
    });
    _tabController = TabController(
      length: statuses.length,
      vsync: this,
      initialIndex: widget.initialIndex,
    );
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        return;
      }

      setState(() {
        selectedStatus = statuses[_tabController.index];
      });

      switch (_tabController.index) {
        case 0:
          context.go('/corrective-actions/pending');
          break;

        case 1:
          context.go('/corrective-actions/completed');
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CorrectiveActionsProvider>(context);

    return provider.isLoading(LoadingType.appointments)
        ? const LoadingIndicator()
        : Column(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: gWhiteColor,
                  border: Border(
                    bottom: BorderSide(
                      color: kLineColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
                      width: 2,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(width: 1.w),
                    _buildCustomTab("Pending", 0),
                    _buildCustomTab("Completed", 1),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    Consumer<CorrectiveActionsProvider>(
                      builder: (context, provider, child) {
                        return CorrectiveActionsAppointmentList(
                          appointments: provider.pending,
                          isCompleted: false,
                        );
                      },
                    ),
                    Consumer<CorrectiveActionsProvider>(
                      builder: (context, provider, child) {
                        return CorrectiveActionsAppointmentList(
                          appointments: provider.completed,
                          isCompleted: true,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
  }

  Widget _buildCustomTab(String text, int index) {
    final bool isSelected = _tabController.index == index;

    return HoverTab(
      text: text,
      isSelected: isSelected,
      onTap: () {
        _tabController.animateTo(index);
      },
    );
  }

  Map<int, String?> selectedClientByTab = {
    0: null,
    1: null,
    2: null,
  };
}
