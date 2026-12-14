import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/constants.dart';

class CommonDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final bool isApp;
  final List<dynamic>? priority;
  final ValueChanged<String?> onChanged;
  final bool isFullBorder;
  final String? Function(String?)? validator;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double? borderWidth;
  final bool showCheckIcon;
  final double contentPadding;

  const CommonDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.priority,
    this.isFullBorder = false,
    this.isApp = false,
    this.validator,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderWidth,
    this.showCheckIcon = true,
    this.contentPadding = 12,
  });

  InputBorder getInputBorder(Color color, double width) {
    return isFullBorder
        ? OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        color: color,
        width: width,
      ),
    )
        : UnderlineInputBorder(
      borderSide: BorderSide(
        color: color,
        width: width,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    final defaultColor = borderColor ?? Colors.grey.shade400;
    final focusColor =
        focusedBorderColor ?? theme.colorScheme.primary;
    final errColor =
        errorBorderColor ?? theme.colorScheme.error;
    final width = borderWidth ?? 1.2;

    // Responsive values without forcing height
    final horizontalPadding =
    isMobile ? contentPadding.clamp(8.0, 12.0) : contentPadding;

    final verticalPadding = isMobile ? 8.0 : 12.0;

    final textSize = isMobile ? fontSize10 : fontSize11;
    final hintSize = isMobile ? fontSize08 : fontSize09;

    final iconSize = isMobile ? 2.h : 2.2.h;

    return DropdownButtonFormField2<String>(
      value: value?.isNotEmpty == true ? value : null,
      isExpanded: true,

      style: TextStyle(
        overflow: TextOverflow.ellipsis,
        fontSize: textSize,
        color: gBlackColor,
        fontFamily: fontBold,
      ),

      decoration: InputDecoration(
        isDense: true,

        // No fixed height.
        // Flutter decides the field height naturally.
        contentPadding: EdgeInsets.symmetric(
          horizontal: horizontalPadding.toDouble(),
          vertical: verticalPadding,
        ),

        border: getInputBorder(
          defaultColor,
          width,
        ),

        enabledBorder: getInputBorder(
          defaultColor,
          width,
        ),

        focusedBorder: getInputBorder(
          focusColor,
          width + 0.3,
        ),

        errorBorder: getInputBorder(
          errColor,
          width,
        ),

        focusedErrorBorder: getInputBorder(
          errColor,
          width + 0.3,
        ),

        fillColor: gWhiteColor,
        filled: true,

        suffixIconConstraints: const BoxConstraints(
          minWidth: 0,
          minHeight: 0,
        ),

        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (showCheckIcon &&
                value != null &&
                value!.isNotEmpty &&
                value != 'Select Vendor')
              Icon(
                Icons.check,
                color: primaryColor,
                size: iconSize,
              ),

            Icon(
              Icons.keyboard_arrow_down,
              color: gGreyColor,
              size: iconSize,
            ),

            const SizedBox(width: 8),
          ],
        ),
      ),

      hint: Text(
        label,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: hintSize,
          fontFamily: fontBook,
          color: gHintTextColor,
        ),
      ),

      buttonStyleData: const ButtonStyleData(
        padding: EdgeInsets.zero,
        width: double.infinity,
      ),

      iconStyleData: const IconStyleData(
        icon: SizedBox.shrink(),
      ),

      dropdownStyleData: DropdownStyleData(
        offset: const Offset(0, -4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: gWhiteColor,
        ),
      ),

      items: priority
          ?.map<DropdownMenuItem<String>>((item) {
        if (item is DropdownMenuItem<String>) {
          return item;
        }

        return DropdownMenuItem<String>(
          value: item.toString(),
          child: Text(
            item.toString(),
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: textSize,
              fontFamily: fontBold,
              color: gBlackColor,
            ),
          ),
        );
      }).toList(),

      validator: validator ??
              (val) {
            if (val == null || val == 'Select Vendor') {
              return 'Please select a vendor';
            }
            return null;
          },

      onChanged: onChanged,
    );
  }
}