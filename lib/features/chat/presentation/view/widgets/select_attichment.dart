import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart' show Assets;

class SelectAttichment extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback onCameraTap;
  final VoidCallback onDocumentTap;
  final VoidCallback onPollTap;
  final VoidCallback onMediaTap;
  final VoidCallback onContactTap;
  final VoidCallback onLocationTap;

  const SelectAttichment({
    super.key,
    required this.onClose,
    required this.onCameraTap,
    required this.onDocumentTap,
    required this.onPollTap,
    required this.onMediaTap,
    required this.onContactTap,
    required this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: ShapeDecoration(
        color: AppColors.primaryButton,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
         
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Share Content',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: onClose,
                child: SvgPicture.asset(Assets.imagesNoAttichment),
              ),
            ],
          ),
          const SizedBox(height: 25),

        
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            childAspectRatio: 0.9,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildOption(
                icon: Assets.imagesAttichmCamera,
                label: 'Camera',
                onTap: onCameraTap,
              ),
              _buildOption(
                icon: Assets.imagesAttichmDocuments,
                label: 'Documents',
                onTap: onDocumentTap,
              ),
              _buildOption(
                icon: Assets.imagesAttichmPoll,
                label: 'Create a poll',
                onTap: onPollTap,
              ),
              _buildOption(
                icon: Assets.imagesAttichmMedia,
                label: 'Media',
                onTap: onMediaTap,
              ),
              _buildOption(
                icon: Assets.imagesAttichmContact,
                label: 'Contact',
                onTap: onContactTap,
              ),
              _buildOption(
                icon: Assets.imagesAttichmLocation,
                label: 'Location',
                onTap: onLocationTap,
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildOption({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        onTap();
        onClose();
      },
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const ShapeDecoration(
              color: Color(0xFFF2F7F6),
              shape: OvalBorder(),
            ),
            child: Center(child: SvgPicture.asset(icon)),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(color: Colors.white, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}


