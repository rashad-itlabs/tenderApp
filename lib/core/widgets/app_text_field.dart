import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../extensions/context_x.dart';
import '../theme/app_dimens.dart';

/// Etiketli input: fokusda mavi halqa, xətada qırmızı, uğurda yaşıl haşiyə.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.label,
    this.labelHint,
    this.hint,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.obscure = false,
    this.prefixIcon,
    this.prefix,
    this.suffix,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.success = false,
    this.inputFormatters,
    this.autofillHints,
    this.focusNode,
    this.dashed = false,
    this.monospace = false,
  });

  final String? label;

  /// Etiketin yanında solğun əlavə mətn, məs. "(VÖEN-dən avtomatik)".
  final String? labelHint;
  final String? hint;
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscure;
  final IconData? prefixIcon;
  final Widget? prefix;
  final Widget? suffix;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final bool success;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;

  /// Avtomatik doldurulan sahə görünüşü.
  final bool dashed;
  final bool monospace;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController(text: widget.initialValue);
  late bool _obscured = widget.obscure;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void didUpdateWidget(covariant AppTextField old) {
    super.didUpdateWidget(old);
    // Bloc-dan gələn dəyər (məs. avtomatik doldurma) controller-ə yazılır.
    if (widget.controller == null &&
        widget.initialValue != null &&
        widget.initialValue != old.initialValue &&
        widget.initialValue != _controller.text) {
      _controller.text = widget.initialValue!;
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    if (widget.focusNode == null) _focus.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final focused = _focus.hasFocus;
    final hasError = widget.errorText != null;

    final borderColor = hasError
        ? p.danger
        : widget.success
            ? p.success
            : focused
                ? p.primary
                : p.border;
    final fill = widget.success
        ? p.successSoft
        : widget.dashed || !widget.enabled
            ? p.surfaceMuted
            : p.inputFill;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text.rich(
            TextSpan(
              text: context.upper(widget.label!),
              children: [
                if (widget.labelHint != null)
                  TextSpan(
                    text: ' ${context.upper(widget.labelHint!)}',
                    style: TextStyle(color: p.textMuted, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
            style: context.text.labelSmall,
          ),
          const SizedBox(height: 7),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: AppRadius.inputAll,
            border: Border.all(color: borderColor, width: focused || hasError || widget.success ? 1.4 : 1),
            boxShadow: [
              if (focused && !hasError)
                BoxShadow(color: p.primary.withValues(alpha: .16), spreadRadius: 4),
            ],
          ),
          child: Row(
            children: [
              if (widget.prefixIcon != null) ...[
                Icon(widget.prefixIcon, size: 20, color: focused ? p.primary : p.textMuted),
                const SizedBox(width: 10),
              ],
              if (widget.prefix != null) ...[widget.prefix!, const SizedBox(width: 10)],
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  readOnly: widget.readOnly,
                  obscureText: _obscured,
                  obscuringCharacter: '•',
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  inputFormatters: widget.inputFormatters,
                  autofillHints: widget.autofillHints,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                    letterSpacing: widget.monospace ? 1 : (_obscured ? 2 : 0),
                    fontFeatures: widget.monospace ? const [FontFeature.tabularFigures()] : null,
                  ),
                  decoration: InputDecoration.collapsed(
                    hintText: widget.hint,
                    hintStyle: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: p.textMuted,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
              if (widget.suffix != null) ...[const SizedBox(width: 8), widget.suffix!],
              if (widget.obscure)
                GestureDetector(
                  onTap: () => setState(() => _obscured = !_obscured),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Icon(
                      _obscured ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      size: 20,
                      color: p.textMuted,
                    ),
                  ),
                ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 160),
          child: hasError
              ? Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(widget.errorText!, style: context.text.bodySmall?.copyWith(color: p.danger)),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
