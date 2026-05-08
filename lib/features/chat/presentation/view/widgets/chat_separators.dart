import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';

class DateSeparator extends StatelessWidget {
  final DateTime date;

  const DateSeparator({super.key, required this.date});

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  @override
  Widget build(BuildContext context) {
    String dateString = "${date.day}/${date.month}/${date.year}";
    final now = DateTime.now();
    if (_isSameDay(date, now)) {
      dateString = "اليوم";
    } else if (_isSameDay(date, now.subtract(const Duration(days: 1)))) {
      dateString = "أمس";
    }

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.secondaryBackground(context).withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderColor(context)),
        ),
        child: Text(
          dateString,
          style: TextStyle(
            color: AppColors.primaryText(context),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class UnreadMessagesSeparator extends StatelessWidget {
  const UnreadMessagesSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          Expanded(child: Divider(color: AppColors.borderColor(context))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryButton.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primaryButton.withOpacity(0.3)),
              ),
              child: Text(
                "رسائل غير مقروءة",
                style: TextStyle(
                  color: AppColors.primaryButton,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(child: Divider(color: AppColors.borderColor(context))),
        ],
      ),
    );
  }
}