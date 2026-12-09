import 'package:flutter/material.dart';

/// Password input for both email sign-in and registration.
class AccountPasswordField extends StatefulWidget {
  const AccountPasswordField({
    super.key,
    required this.controller,
    required this.isSigningUp,
    required this.enabled,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool isSigningUp;
  final bool enabled;
  final VoidCallback? onSubmitted;

  @override
  State<AccountPasswordField> createState() => _AccountPasswordFieldState();
}

class _AccountPasswordFieldState extends State<AccountPasswordField> {
  bool _obscure = true;

  @override
  void didUpdateWidget(covariant AccountPasswordField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled || widget.isSigningUp != oldWidget.isSigningUp) {
      _obscure = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: _obscure,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      autofillHints: widget.isSigningUp
          ? const [AutofillHints.newPassword]
          : const [AutofillHints.password],
      decoration: InputDecoration(
        labelText: widget.isSigningUp ? '密码（至少 8 位）' : '密码',
        prefixIcon: const Icon(Icons.lock_outline),
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: _obscure ? '显示密码' : '隐藏密码',
          onPressed: widget.enabled
              ? () => setState(() => _obscure = !_obscure)
              : null,
          icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
        ),
      ),
      validator: (value) {
        final password = value ?? '';
        if (password.isEmpty) return '请输入密码';
        if (widget.isSigningUp && password.length < 8) {
          return '密码至少需要 8 位';
        }
        return null;
      },
      onFieldSubmitted: widget.enabled ? (_) => widget.onSubmitted?.call() : null,
    );
  }
}
