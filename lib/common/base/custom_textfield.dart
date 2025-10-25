import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zign/common/core/constants/app_colors.dart';
import 'package:zign/common/core/utils/font.dart';

enum TextFieldType { Default, PhoneNumber }

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String placeholderText;
  final TextFieldType type;
  final bool isEnabled;
  final String? errorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final AppFontTypeScale floatingLabelFontScale;
  final bool alwaysShowFloatingLabel;
  final bool showPlaceholder;
  final FocusNode? focusNode;
  final bool isPassword;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.placeholderText,
    this.focusNode,
    this.type = TextFieldType.Default,
    this.isEnabled = true,
    this.errorText,
    this.keyboardType,
    this.inputFormatters,
    this.alwaysShowFloatingLabel = false,
    this.showPlaceholder = true,
    this.floatingLabelFontScale = AppFontTypeScale.caption,
    this.isPassword = false,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  FocusNode _focusNode = FocusNode();
  bool _isObscured = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(() {
      if (mounted) setState(() {});
    });
    widget.controller.addListener(() {
      if (mounted) setState(() {});
    });
    _isObscured = widget.isPassword;
  }

  @override
  void dispose() {
    _focusNode.removeListener(() {});
    widget.controller.removeListener(() {});
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final bool isFocused = _focusNode.hasFocus;
    final bool hasText = widget.controller.text.isNotEmpty;
    final bool hasPhoneNumberPrefix = widget.type == TextFieldType.PhoneNumber;

    final Color borderColor = isError ? AppColors.red1 : AppColors.gray1;
    final borderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide(color: borderColor, width: 1.0),
    );
    final disabledBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide(color: AppColors.gray1, width: 1.0),
    );

    final EdgeInsetsGeometry currentInputContentPadding = EdgeInsets.only(
      top: 18,
      bottom: 18,
      left: hasPhoneNumberPrefix ? 0 : 12.0, // Tetap atur padding kiri untuk prefix
      right: 12.0,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFormField(
          textAlignVertical: TextAlignVertical.center,
          maxLength: hasPhoneNumberPrefix ? 12 : null,
          enabled: widget.isEnabled,
          controller: widget.controller,
          obscureText: _isObscured,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          cursorColor: isError ? AppColors.red1 : AppColors.primaryColor,
          cursorWidth: 2.0,
          cursorHeight: 24.0,
          style: AppFont.getFont(scale: AppFontTypeScale.bodyDefaultMedium, color: AppColors.black1),
          decoration: InputDecoration(
            counterText: "",
            isCollapsed: true,
            filled: true,
            fillColor: widget.isEnabled ? Colors.transparent : AppColors.gray2,

            hintText: widget.placeholderText,

            hintStyle: AppFont.getFont(scale: AppFontTypeScale.bodyDefaultMedium, color: AppColors.gray1),
            contentPadding: currentInputContentPadding,
            enabledBorder: borderStyle,
            focusedBorder: borderStyle,
            disabledBorder: disabledBorder,
            errorBorder: borderStyle,
            focusedErrorBorder: borderStyle,
            suffixIcon: widget.isPassword
                ? _buildToggleVisibilityButton() // Jika password, tampilkan ikon mata
                : (hasText && isFocused && widget.isEnabled) // Jika bukan, gunakan logika lama
                ? _buildClearButton()
                : null,
            prefixIcon: hasPhoneNumberPrefix
                ? _buildPhoneNumberPrefix()
                : null,
          ),
        ),
        if (isError && widget.isEnabled)
          Padding(
            padding: const EdgeInsets.only(top: 4.0, left: 12.0, right: 12.0),
            child: Text(
              widget.errorText!,
              style: AppFont.getFont(scale: AppFontTypeScale.caption, color: AppColors.red1),
            ),
          ),
      ],
    );
  }

  Widget _buildToggleVisibilityButton() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isObscured = !_isObscured;
        });
      },
      child: Padding(
        padding: const EdgeInsets.all(13.0), // Samakan padding dgn clear button
        child: Icon(
          _isObscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          size: 22,
          color: AppColors.gray1, // Gunakan warna netral
        ),
      ),
    );
  }

  Widget _buildClearButton() {
    return GestureDetector(
      onTap: () {
        widget.controller.clear();
      },
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: CircleAvatar(
          radius: 11,
          backgroundColor: AppColors.black1,
          child: const CircleAvatar(
            radius: 10,
            backgroundColor: Colors.white,
            child: Icon(Icons.close, size: 14, color: AppColors.black1),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneNumberPrefix() {
    return Padding(
      // Cukup atur padding horizontal, vertikal akan diatur oleh InputDecoration
      padding: const EdgeInsets.only(left: 12, right: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🇮🇩 +62', style: AppFont.getFont(scale: AppFontTypeScale.bodyDefaultMedium)),
        ],
      ),
    );
  }
}