import 'package:flutter/material.dart';

import '../core/app_theme.dart';

bool containsArabic(String text) => RegExp(r'[\u0600-\u06FF]').hasMatch(text);

class ChatBubble extends StatelessWidget {
  final String text;
  final String time;
  final bool isUser;
  final bool isError;
  final String? note;
  final Widget? footer;

  const ChatBubble({
    super.key,
    required this.text,
    required this.time,
    required this.isUser,
    this.isError = false,
    this.note,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg = isUser
        ? AppColors.primary
        : (isError ? AppColors.warnCard : AppColors.botBubble);
    final Color fg = isUser
        ? Colors.white
        : (isError ? AppColors.warnText : AppColors.textPrimary);
    final Color sub = isUser ? Colors.white70 : AppColors.textSecondary;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Directionality(
                textDirection: containsArabic(text)
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: Text(
                  text,
                  style: TextStyle(
                    color: fg,
                    fontSize: 15,
                    height: 1.35,
                    fontWeight: isUser ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (note != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    note!,
                    style: TextStyle(
                      color: sub,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              if (footer != null) footer!,
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Text(time, style: TextStyle(color: sub, fontSize: 11)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
