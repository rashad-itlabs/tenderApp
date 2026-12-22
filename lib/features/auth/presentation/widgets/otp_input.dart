import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/extensions/context_x.dart';

/// 6 xanalı OTP sahəsi. Görünməz TextField klaviaturanı və SMS avtomatik doldurmanı idarə edir.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.length,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.autofocus = false,
    this.hasError = false,
  });

  final int length;
  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final bool autofocus;
  final bool hasError;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  late final TextEditingController _controller = TextEditingController(text: widget.value);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant OtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final value = widget.value;
    return SizedBox(
      height: 56,
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < widget.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _Cell(
                    digit: i < value.length ? value[i] : null,
                    active: _focus.hasFocus && i == value.length.clamp(0, widget.length - 1),
                    error: widget.hasError,
                  ),
                ),
              ],
            ],
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                enabled: widget.enabled,
                autofocus: widget.autofocus,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: widget.length,
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: widget.onChanged,
                style: TextStyle(color: p.textPrimary),
                decoration: const InputDecoration(counterText: '', border: InputBorder.none),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.digit, required this.active, required this.error});

  final String? digit;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final filled = digit != null;
    final border = error
        ? p.danger
        : active
            ? p.primary
            : filled
                ? p.primarySoftBorder
                : p.border;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? p.primarySoft : p.inputFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: active ? 1.8 : 1.2),
        boxShadow: [if (active) BoxShadow(color: p.primary.withValues(alpha: .15), spreadRadius: 4)],
      ),
      child: filled
          ? Text(digit!, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: p.textPrimary))
          : active
              ? Container(width: 2, height: 24, color: p.primary)
              : null,
    );
  }
}
