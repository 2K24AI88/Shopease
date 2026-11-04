import 'package:flutter/material.dart';

/// The main button of the app. Orange (filled) by default, or navy outlined.
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = false,
    this.compact = false,
    this.expanded = false,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Navy outline instead of an orange fill.
  final bool outlined;

  /// A smaller button for use inside list tiles.
  final bool compact;

  /// Take the full available width.
  final bool expanded;

  /// Show a spinner and ignore taps.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final Widget content = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: outlined ? null : Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: compact ? 18 : 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final VoidCallback? action = isLoading ? null : onPressed;
    final Size minimumSize = Size(0, compact ? 40 : 52);
    final TextStyle textStyle = TextStyle(
      fontSize: compact ? 14 : 16,
      fontWeight: FontWeight.w700,
    );

    final Widget button = outlined
        ? OutlinedButton(
            onPressed: action,
            style: OutlinedButton.styleFrom(
              minimumSize: minimumSize,
              textStyle: textStyle,
            ),
            child: content,
          )
        : ElevatedButton(
            onPressed: action,
            style: ElevatedButton.styleFrom(
              minimumSize: minimumSize,
              textStyle: textStyle,
            ),
            child: content,
          );

    return SizedBox(
      width: expanded ? double.infinity : null,
      child: button,
    );
  }
}
