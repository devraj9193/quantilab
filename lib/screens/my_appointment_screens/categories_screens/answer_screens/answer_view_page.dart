
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../controllers/models/categories_model/completed_answers_model.dart';
import '../../../../controllers/providers/categories_provider.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/opacity_to_alpha.dart';
import '../../../../widgets/common_widgets.dart';

class AnswerTabView extends StatefulWidget {
  final int appointmentId;
  final String tabName;

  const AnswerTabView({
    super.key,
    required this.appointmentId,
    required this.tabName,
  });

  @override
  State<AnswerTabView> createState() => _AnswerTabViewState();
}

class _AnswerTabViewState extends State<AnswerTabView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<CategoriesProvider>().fetchCompletedAnswers(
        context,
        widget.tabName,
        widget.appointmentId,
      );
    });
  }

  @override
  void didUpdateWidget(covariant AnswerTabView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.appointmentId != widget.appointmentId ||
        oldWidget.tabName != widget.tabName) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        context.read<CategoriesProvider>().fetchCompletedAnswers(
          context,
          widget.tabName,
          widget.appointmentId,
        );
      });
    }
  }

  String _clean(String? value) {
    if (value == null || value.trim().isEmpty || value.trim() == 'null') {
      return '';
    }
    return value.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoriesProvider>(
      builder: (context, provider, _) {
        if (provider.isAnswersLoading) {
          return Center(
            child: buildThreeBounceIndicator(color: primaryColor),
          );
        }

        final categories = provider.completedAnswers;

        if (categories.isEmpty) {
          return _emptyState();
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(
            top: 1.h,
            bottom: 3.h,
            left: 0.5.w,
            right: 0.5.w,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];

            return _animatedEntry(
              index: index,
              child: _categoryCard(category, index),
            );
          },
        );
      },
    );
  }

  Widget _animatedEntry({
    required int index,
    required Widget child,
  }) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('${widget.tabName}_$index'),
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index % 5) * 90),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - value)),
            child: Transform.scale(
              scale: 0.97 + (0.03 * value),
              child: child,
            ),
          ),
        );
      },
    );
  }

  Widget _categoryCard(CompletedAnswers category, int index) {
    final subcategories = category.subcategories ?? [];

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.16)),
        ),
        boxShadow: [
          BoxShadow(
            color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.045)),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _categoryHeader(category, index),
          Padding(
            padding: EdgeInsets.fromLTRB(3.w, 1.5.h, 3.w, 1.h),
            child: Column(
              children: [
                if (subcategories.isEmpty)
                  _noSubcategory()
                else
                  ...subcategories.asMap().entries.map((entry) {
                    return _animatedEntry(
                      index: entry.key,
                      child: _subcategoryCard(entry.value),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryHeader(CompletedAnswers category, int index) {
    final title = _clean(category.categoryName);
    final count = (category.subcategories ?? []).fold<int>(
      0,
          (total, subcategory) =>
      total + (subcategory.questions?.length ?? 0),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.8.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryColor.withAlpha(AlphaHelper.fromOpacity(0.15)),
            primaryColor.withAlpha(AlphaHelper.fromOpacity(0.045)),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.12)),
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.12)),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.fact_check_outlined,
              color: primaryColor,
              size: 23,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.isEmpty ? 'Category' : title,
                  style: TextStyle(
                    fontSize: fontSize14,
                    fontFamily: fontMedium,
                    color: gBlackColor,
                  ),
                ),
                SizedBox(height: 0.4.h),
                Text(
                  '$count ${count == 1 ? 'question' : 'questions'}',
                  style: TextStyle(
                    fontSize: fontSize10,
                    fontFamily: fontBook,
                    color: gHintTextColor,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.7.h),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
              ),
            ),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: fontSize11,
                fontFamily: fontMedium,
                color: primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _subcategoryCard(CompletedSubcategories subCategory) {
    final title = _clean(subCategory.subcategoryName);
    final questions = subCategory.questions ?? [];

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 1.5.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: gBgColor.withAlpha(AlphaHelper.fromOpacity(0.55)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.13)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.folder_open_outlined,
                  size: 18,
                  color: primaryColor,
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 0.5.h),
                  child: Text(
                    title.isEmpty ? 'Subcategory' : title,
                    style: TextStyle(
                      fontSize: fontSize12,
                      fontFamily: fontMedium,
                      color: gBlackColor,
                    ),
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.4.h),
                decoration: BoxDecoration(
                  color: gWhiteColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${questions.length}',
                  style: TextStyle(
                    fontSize: fontSize10,
                    fontFamily: fontMedium,
                    color: gHintTextColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.5.h),
          if (questions.isEmpty)
            _noQuestions()
          else
            ...questions.asMap().entries.map((entry) {
              return _questionCard(entry.value, entry.key);
            }),
        ],
      ),
    );
  }

  Widget _questionCard(CompletedQuestions question, int index) {
    final questionText = _clean(question.question);
    final answer = _clean(question.answer);
    final comment = _clean(question.comment);
    final file = _clean(question.file);

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 1.2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.14)),
        ),
        boxShadow: [
          BoxShadow(
            color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.025)),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 27,
                height: 27,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: fontSize10,
                    fontFamily: fontMedium,
                    color: primaryColor,
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  questionText.isEmpty ? 'Question not available' : questionText,
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontMedium,
                    color: gBlackColor,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.5.h),

          // Answer section
          _detailSection(
            icon: Icons.check_circle_outline_rounded,
            title: 'Answer',
            value: answer,
            iconColor: Colors.green.shade700,
            backgroundColor: Colors.green.withAlpha(AlphaHelper.fromOpacity(0.055)),
          ),

          // Comment section
          if (comment.isNotEmpty) ...[
            SizedBox(height: 1.h),
            _detailSection(
              icon: Icons.mode_comment_outlined,
              title: 'Comment',
              value: comment,
              iconColor: Colors.orange.shade800,
              backgroundColor:
              Colors.orange.withAlpha(AlphaHelper.fromOpacity(0.07)),
            ),
          ],

          // File attachment section
          if (file.isNotEmpty) ...[
            SizedBox(height: 1.h),
            _fileAttachment(file),
          ],
        ],
      ),
    );
  }

  Widget _detailSection({
    required IconData icon,
    required String title,
    required String value,
    required Color iconColor,
    required Color backgroundColor,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.2.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor),
          SizedBox(width: 2.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: fontSize10,
                    fontFamily: fontMedium,
                    color: iconColor,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  value.isEmpty ? 'No answer provided' : value,
                  style: TextStyle(
                    fontSize: fontSize11,
                    fontFamily: fontBook,
                    color: gBlackColor,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fileAttachment(String file) {
    final uri = Uri.tryParse(file);
    final isWebUrl = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;

    return Material(
      color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.06)),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: isWebUrl ? () => _openFile(uri) : null,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.2.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.15)),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.12)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.attach_file_rounded,
                  color: primaryColor,
                  size: 20,
                ),
              ),
              SizedBox(width: 2.5.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Attachment',
                      style: TextStyle(
                        fontSize: fontSize11,
                        fontFamily: fontMedium,
                        color: gBlackColor,
                      ),
                    ),
                    SizedBox(height: 0.4.h),
                    Text(
                      _fileName(file),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: fontSize10,
                        fontFamily: fontBook,
                        color: gHintTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 2.w),
              Icon(
                isWebUrl
                    ? Icons.open_in_new_rounded
                    : Icons.insert_drive_file_outlined,
                color: primaryColor,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _fileName(String file) {
    final uri = Uri.tryParse(file);

    if (uri != null && uri.pathSegments.isNotEmpty) {
      final name = uri.pathSegments.last;
      if (name.isNotEmpty) return Uri.decodeComponent(name);
    }

    return file;
  }

  Future<void> _openFile(Uri uri) async {
    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open this attachment')),
        );
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open this attachment')),
      );
    }
  }

  Widget _noSubcategory() {
    return _smallMessage(
      icon: Icons.folder_off_outlined,
      message: 'No subcategories available',
    );
  }

  Widget _noQuestions() {
    return _smallMessage(
      icon: Icons.question_answer_outlined,
      message: 'No questions available',
    );
  }

  Widget _smallMessage({
    required IconData icon,
    required String message,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 17, color: gHintTextColor),
          SizedBox(width: 2.w),
          Text(
            message,
            style: TextStyle(
              fontSize: fontSize10,
              fontFamily: fontBook,
              color: gHintTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.08)),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.assignment_outlined,
                size: 40,
                color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.7)),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'No completed answers',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize14,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
            SizedBox(height: 0.8.h),
            Text(
              'There are no answers available for this category yet.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize11,
                fontFamily: fontBook,
                color: gHintTextColor,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}