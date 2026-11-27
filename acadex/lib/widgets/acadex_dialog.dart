import 'package:flutter/material.dart';

import '../app.dart';

class AcadexDialog extends StatelessWidget {
  const AcadexDialog({
    super.key,
    this.title,
    this.content,
    this.actions,
    this.width,
  });

  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final dialogTheme = Theme.of(context).copyWith(
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        labelStyle: TextStyle(
          color: Color(0xFF9AA4B2),
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: TextStyle(
          color: Color(0xFF9AA4B2),
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
          borderSide: BorderSide(color: AcadexApp.powderBlue, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      ),
      textTheme: Theme.of(context).textTheme.copyWith(
        bodyMedium: const TextStyle(color: AcadexApp.midnightNavy),
        bodyLarge: const TextStyle(color: AcadexApp.midnightNavy),
        titleMedium: const TextStyle(color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AcadexApp.powderBlue,
          foregroundColor: AcadexApp.midnightNavy,
          minimumSize: const Size(132, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AcadexApp.powderBlue,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );

    final titleWidget = title == null
        ? null
        : DefaultTextStyle(
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
            child: title!,
          );

    return Theme(
      data: dialogTheme,
      child: Dialog(
        backgroundColor: AcadexApp.midnightNavy,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(36)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width ?? 520),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 26, 28, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: titleWidget ?? const SizedBox()),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Close',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 36,
                        height: 36,
                      ),
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                if (content != null) ...[
                  const SizedBox(height: 28),
                  Flexible(child: content!),
                ],
                if (actions != null && actions!.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12,
                    runSpacing: 12,
                    children: actions!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AcadexDialogPickerField extends StatelessWidget {
  const AcadexDialogPickerField({
    super.key,
    required this.label,
    required this.value,
    required this.hint,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String? value;
  final String hint;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Color(0xFF9AA4B2),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value ?? hint,
                      style: TextStyle(
                        color: value == null
                            ? const Color(0xFF9AA4B2)
                            : AcadexApp.midnightNavy,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(icon, color: AcadexApp.midnightNavy),
            ],
          ),
        ),
      ),
    );
  }
}
