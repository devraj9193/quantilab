import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/constants.dart';

enum TextFieldBorderType { underline, full }

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final bool readOnly;
  final VoidCallback? onTap;
  final Color? fillColor;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final Widget? suffixWidget;
  final int maxLength;
  final TextFieldBorderType borderType;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool? autofocus;
  final Color? borderClr;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double? borderWidth;
  final FocusNode? focusNode;
  final ValueChanged<String>? onFieldSubmitted;
  final bool obscureText;
  final TextAlign align;
  final double contentPadding;
  final bool enable;
  final List<TextInputFormatter>? inputFormatters;
  final double? radius;

  const CustomTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.readOnly = false,
    this.onTap,
    this.maxLength = 1,
    this.fillColor,
    this.prefixIcon,
    this.suffixIcon,
    this.suffixWidget,
    this.borderType = TextFieldBorderType.underline,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofocus = false,
    this.borderClr,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderWidth,
    this.focusNode,
    this.onFieldSubmitted,
    this.obscureText = false,
    this.align = TextAlign.start,
    this.contentPadding = 12,
    this.enable = true,
    this.inputFormatters,
    this.radius,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    // Natural TextField height — no fixed height
    final horizontalPadding =
        isMobile ? contentPadding.clamp(8.0, 12.0) : contentPadding;

    final verticalPadding = isMobile ? 8.0 : 12.0;

    final textSize = isMobile ? fontSize10 : fontSize11;
    final hintSize = isMobile ? fontSize08 : fontSize09;

    final iconSize = isMobile ? 2.h : 2.2.h;
    final suffixIconSize = isMobile ? 2.h : 2.2.h;

    final effectiveBorderColor =
        enable ? (borderClr ?? borderColor) : Colors.transparent;

    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofocus: autofocus ?? false,
      focusNode: focusNode,
      onFieldSubmitted: onFieldSubmitted,
      obscureText: obscureText,
      textAlign: align,
      enabled: enable,
      maxLength: maxLength == 1 ? null : maxLength,
      inputFormatters: inputFormatters,
      cursorColor: primaryColor,
      style: TextStyle(
        fontSize: textSize,
        color: gTextColor,
        fontFamily: fontBold,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: hintSize,
          color: gHintTextColor,
          fontFamily: fontBook,
        ),
        filled: fillColor != null,
        fillColor: fillColor,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: horizontalPadding.toDouble(),
          vertical: verticalPadding,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(
                prefixIcon,
                size: iconSize,
                color: gHintTextColor,
              )
            : null,
        suffixIcon: suffixWidget ??
            (suffixIcon != null
                ? Icon(
                    suffixIcon,
                    size: suffixIconSize,
                    color: gHintTextColor,
                  )
                : null),
        border: _border(effectiveBorderColor),
        enabledBorder: _border(effectiveBorderColor),
        focusedBorder: _border(
          focusedBorderColor ?? primaryColor,
        ),
        errorBorder: _border(
          errorBorderColor ?? Colors.red,
        ),
        focusedErrorBorder: _border(
          errorBorderColor ?? Colors.red,
        ),
        counterText: '',
      ),
    );
  }

  InputBorder _border(Color color) {
    if (borderType == TextFieldBorderType.underline) {
      return UnderlineInputBorder(
        borderSide: BorderSide(
          color: color,
          width: borderWidth ?? 1,
        ),
      );
    }

    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius ?? 8),
      borderSide: BorderSide(
        color: color,
        width: borderWidth ?? 1,
      ),
    );
  }
}
