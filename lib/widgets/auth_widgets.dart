import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// Shared look for the Login and Register panels using the logo's green.
class AuthScaffold extends StatelessWidget {
  final Widget child;
  final bool showBack;
  const AuthScaffold({super.key, required this.child, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: child,
                ),
              ),
            ),
            if (showBack)
              Positioned(
                top: 4,
                left: 4,
                child: IconButton(
                  tooltip: 'Back',
                  icon: Icon(Icons.arrow_back, color: AppColors.green800),
                  onPressed: () => Navigator.maybePop(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The logo-green card: logo, title, then [children].
class AuthPanel extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool showLogo;
  const AuthPanel({
    super.key,
    required this.title,
    required this.children,
    this.showLogo = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
      decoration: BoxDecoration(
        color: AppColors.green600,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.green700),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 30,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showLogo)
            Center(
              child: Container(
                width: 96,
                height: 96,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Image.asset(
                  'assets/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.event,
                    size: 48,
                    color: AppColors.green600,
                  ),
                ),
              ),
            ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w300,
              letterSpacing: 0.5,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 22),
          ...children,
        ],
      ),
    );
  }
}

/// A soft dark input field with a small hint, like the reference design.
class AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final bool obscure;
  final Widget? suffix;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final TextInputAction? action;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final TextCapitalization capitalization;
  final String? errorText;

  const AuthField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.obscure = false,
    this.suffix,
    this.readOnly = false,
    this.onTap,
    this.keyboardType,
    this.action,
    this.onSubmitted,
    this.onChanged,
    this.capitalization = TextCapitalization.none,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      textInputAction: action,
      onSubmitted: onSubmitted,
      onChanged: onChanged,
      textCapitalization: capitalization,
      cursorColor: AppColors.green300,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54, fontSize: 14),
        prefixIcon: icon == null
            ? null
            : Icon(icon, color: Colors.white54, size: 20),
        suffixIcon: suffix,
        errorText: errorText,
        errorStyle: const TextStyle(color: Color(0xFFFFCDD2), fontSize: 12),
        filled: true,
        fillColor: const Color(0x1FFFFFFF),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.green400, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFFFCDD2)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFFFCDD2), width: 1.5),
        ),
      ),
    );
  }
}

/// Wide button with a green gradient (the "LOGIN" button).
class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.6 : 1,
      child: Material(
        borderRadius: BorderRadius.circular(6),
        clipBehavior: Clip.antiAlias,
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.green400,
                AppColors.green600,
                AppColors.green700,
              ],
            ),
          ),
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              height: 48,
              child: Center(
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wide outlined button (the "REGISTER" button).
class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const GhostButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white70,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: Colors.white38),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          letterSpacing: 1.5,
          fontSize: 14,
        ),
      ),
      child: Text(label.toUpperCase()),
    );
  }
}

class AuthErrorMessage extends StatelessWidget {
  final String message;
  const AuthErrorMessage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0x33B3261E),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0x99FFCDD2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFFFCDD2), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFFFFCDD2), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

const genderOptions = ['Male', 'Female', 'Prefer not to say'];

/// Gender selection styled like the other form fields.
class GenderPicker extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final bool dark;
  final String? errorText;
  const GenderPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.dark = false,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? Colors.white : AppColors.green800;
    return DropdownButtonFormField<String>(
      initialValue: value.isEmpty ? null : value,
      isExpanded: true,
      dropdownColor: dark ? AppColors.green700 : Colors.white,
      style: TextStyle(color: foreground, fontSize: 15),
      iconEnabledColor: dark ? Colors.white70 : AppColors.green700,
      decoration: InputDecoration(
        hintText: 'Gender',
        hintStyle: TextStyle(
          color: dark ? Colors.white54 : AppColors.green700,
          fontSize: 14,
        ),
        prefixIcon: Icon(
          Icons.wc,
          color: dark ? Colors.white70 : AppColors.green700,
          size: 20,
        ),
        errorText: errorText,
        errorStyle: TextStyle(
          color: dark ? const Color(0xFFFFCDD2) : const Color(0xFFB3261E),
          fontSize: 12,
        ),
        filled: true,
        fillColor: dark ? const Color(0x1FFFFFFF) : AppColors.green50,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.green400, width: 1.5),
        ),
      ),
      items: genderOptions
          .map(
            (gender) => DropdownMenuItem(
              value: gender,
              child: Text(gender, style: TextStyle(color: foreground)),
            ),
          )
          .toList(),
      onChanged: (gender) {
        if (gender != null) onChanged(gender);
      },
    );
  }
}

String dateText(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
