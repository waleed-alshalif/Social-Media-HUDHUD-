// lib/features/chat/presentation/view/widgets/location_message_bubble.dart

import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class LocationMessageBubble extends StatelessWidget {
  final String coordinates;
  final bool isSender;

  const LocationMessageBubble({
    super.key,
    required this.coordinates,
    required this.isSender,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        top: 8,
        right: isSender ? 20 : 60,
        left: isSender ? 60 : 20,
      ),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.7,
      ),
      decoration: BoxDecoration(
       color: isSender
            ? AppColors.chatButtonsender(context)
            : AppColors.chatButtonresive(context),
        borderRadius: BorderRadius.only(
          topLeft: isSender ? const Radius.circular(15) : const Radius.circular(5),
          topRight: isSender ? const Radius.circular(5) : const Radius.circular(16),
          bottomLeft: isSender ? const Radius.circular(15) : const Radius.circular(0),
          bottomRight: isSender ? const Radius.circular(0) : const Radius.circular(15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(5),
              ),
              image: const DecorationImage(
                image: AssetImage('assets/map_placeholder.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'موقع مشارك',
                  style: AppTextStyles.regular12(context).copyWith(
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.location_on,
                  color: Colors.red,
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
