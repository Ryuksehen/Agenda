import 'package:flutter/material.dart';

/// Campo de texto reutilizable sobre [TextFormField] que hereda el estilo
/// global definido en `InputDecorationThemeData`.
class CustomInput extends StatelessWidget {
  const CustomInput({
    super.key,
    this.controller,
    this.focusNode,
    required this.label,
    this.hint,
    this.initialValue,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.onChanged,
    this.onTap,
    this.onFieldSubmitted,
    this.onSaved,
    this.autovalidateMode,
    this.textCapitalization = TextCapitalization.none,
  }) : assert(
         controller == null || initialValue == null,
         'No se puede especificar controller e initialValue al mismo tiempo.',
       ),
       assert(
         !obscureText || maxLines == 1,
         'Un campo con obscureText debe tener maxLines igual a 1.',
       ),
       assert(
         minLines == null || maxLines == null || maxLines >= minLines,
         'maxLines debe ser mayor o igual que minLines.',
       );

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String label;
  final String? hint;
  final String? initialValue;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLength;
  final int? maxLines;
  final int? minLines;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final GestureTapCallback? onTap;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldSetter<String>? onSaved;
  final AutovalidateMode? autovalidateMode;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        counterText: maxLength == null ? '' : null,
      ),
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLength: maxLength,
      maxLines: maxLines,
      minLines: minLines,
      obscureText: obscureText,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      onChanged: onChanged,
      onTap: onTap,
      onFieldSubmitted: onFieldSubmitted,
      onSaved: onSaved,
      autovalidateMode: autovalidateMode,
      textCapitalization: textCapitalization,
    );
  }
}
