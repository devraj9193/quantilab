import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controllers/models/auth_models/login_model.dart';
import '../../../controllers/models/categories_model/get_appointments_model.dart';
import '../../../controllers/providers/categories_provider.dart';
import '../../../utils/app_config.dart';
import '../../../utils/constants.dart';
import '../../../utils/internet_checker.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/permission_utils.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/common_app_bar_widget.dart';
import '../../../widgets/common_widgets.dart';
import '../widgets/reports_widget/common_drop_down.dart';
import '../widgets/reports_widget/custom_date_text_field.dart';
import 'get_sample_reports_Screen.dart';

class SampleReportsScreen extends StatefulWidget {
  final Ongoing appointment;
  final UserDetails? userDetails;
  const SampleReportsScreen({
    super.key,
    required this.appointment,
    this.userDetails,
  });

  @override
  State<SampleReportsScreen> createState() => _SampleReportsScreenState();
}

class _SampleReportsScreenState extends State<SampleReportsScreen>
    with TickerProviderStateMixin {
  TabController? _tabController;
  bool _isLoading = true;
  bool readonlyMode = false;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<CategoriesProvider>(context, listen: false);

    readonlyMode = PermissionUtils.isReadonly(widget.userDetails);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await provider.fetchReportCategories();
      await provider.fetchSampleReports(widget.appointment.id ?? 0);
      provider.clearSamples();
      provider.addSampleRow();

      if (provider.getSampleReportsList.isNotEmpty) {
        _tabController = TabController(
          length: readonlyMode ? 1 : 2,
          vsync: this,
        );
      }

      setState(() {
        _isLoading = false;
      });
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _onAddRow(int index) {
    final provider = Provider.of<CategoriesProvider>(context, listen: false);
    final item = provider.items[index];

    if (item.textController.text.trim().isEmpty ||
        item.selectedOption == null) {
      _showError("Please fill out Sample and Type before adding another.");
      return;
    }
    provider.addSampleRow();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  Future<void> submitData(CategoriesProvider provider) async {
    for (var item in provider.items) {
      if (item.textController.text.trim().isEmpty ||
          item.selectedOption == null) {
        _showError("All Sample fields and Types are required.");
        return;
      }
    }

    final jsonData = {
      "appointment_id": widget.appointment.id,
      "categories": provider.toJson(),
    };

    await provider.submitReportsData(context, jsonData);
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gWhiteColor,
        appBar: CommonAppBarWidget(
          showTitleText: true,
          title: 'Samples',
          onBackTap: () => Navigator.pop(context),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: responsive.isMobile ? 3.w : 30.w,vertical: 2.h),
          child: Consumer<CategoriesProvider>(
            builder: (context, provider, _) {
              if (_isLoading) {
                return Center(
                    child: buildThreeBounceIndicator(color: primaryColor));
              }

              final hasReports = provider.getSampleReportsList.isNotEmpty;

              if (hasReports && _tabController == null) {
                _tabController = TabController(
                  length: readonlyMode ? 1 : 2,
                  vsync: this,
                );
              }

              if (!hasReports && !readonlyMode) {
                return _mainForm(provider);
              }

              return Column(
                children: [
                  _buildTabBar(),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: readonlyMode
                          ? [
                        GetSampleReportsScreen(
                          appointment: widget.appointment,
                          isNotCompleted: true,
                        )
                      ]
                          : [
                        _mainForm(provider),
                        GetSampleReportsScreen(
                          appointment: widget.appointment,
                          isNotCompleted: true,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    final responsive = ResponsiveHelper(context);

    return Container(
      height: responsive.isMobile ?  6.h : 8.h,
      margin: EdgeInsets.symmetric(vertical: 1.h),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: appointmentTabColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            blurRadius: 5,
            color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
            offset: Offset(2, 3),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(8),
        ),
        dividerColor: Colors.transparent,
        labelStyle: TextStyle(
          color: gWhiteColor,
          fontSize: fontSize14,
          fontFamily: kFontMedium,
        ),
        unselectedLabelStyle: TextStyle(
          color: gBlackColor,
          fontSize: fontSize13,
          fontFamily: kFontBook,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: gWhiteColor,
        unselectedLabelColor: gBlackColor,
        tabs: readonlyMode
            ? const [Tab(text: "Submitted")]
            : const [
          Tab(text: "New"),
          Tab(text: "Submitted"),
        ],
      ),
    );
  }

  Widget _mainForm(CategoriesProvider provider) {
    final responsive = ResponsiveHelper(context);
    final items = provider.items;
    final dropdownItems = provider.getReports;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 2.h),
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, index) {
              final item = items[index];
              return Card(
                margin: EdgeInsets.only(bottom: 2.h),
                child: Padding(
                  padding: EdgeInsets.all(10.dp),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            CustomTextField(
                              fillColor: Colors.transparent,
                              hintText: "Enter Text",
                              controller: item.textController,
                              borderType: TextFieldBorderType.full,
                            ),
                            SizedBox(height: 1.h),
                            CommonDropdown(
                              label: 'Select Report',
                              value: item.selectedOption,
                              items: dropdownItems,
                              isReport: true,
                              isFullBorder: true,
                              borderColor: gGreyColor
                                  .withAlpha(AlphaHelper.fromOpacity(0.3)),
                              showCheckIcon: false,
                              validator: (val) =>
                              (val == null || val.trim().isEmpty)
                                  ? 'Please Select a Report'
                                  : null,
                              onChanged: (value) => item.selectedOption = value,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 1.w),
                      Column(
                        children: [
                          if (index == items.length - 1)
                            IconButton(
                              icon: const Icon(Icons.add_circle,
                                  color: Colors.green),
                              onPressed: () => _onAddRow(index),
                            ),
                          if (items.length > 1)
                            IconButton(
                              icon: const Icon(Icons.remove_circle,
                                  color: Colors.red),
                              onPressed: () => provider.removeSampleRow(index),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (!readonlyMode &&
            MediaQuery.of(context).viewInsets.bottom == 0)
          Center(
            child: ButtonWidget(
              text: "Submit",
              onPressed:
              provider.submitReports ? null : () async {
                final isOnline = await NetworkUtils.isOnline();
                debugPrint("Is Online : $isOnline");

                if (isOnline) {
                  submitData(provider);
                } else {
                  AppConfig().showSnackBar(
                      context, "You're offline, cannot save checklist",
                      isError: true);
                }
              },
              isLoading: provider.submitReports,
              radius: 8,
            ),
          ),
      ],
    );
  }
}

