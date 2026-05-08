import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class ChatAttachmentSheet extends StatelessWidget {
  final Function(String type, dynamic content) onAttachmentSelected;
  // لم نعد بحاجة لـ onCameraTap هنا لأننا سنعالجه داخلياً

  const ChatAttachmentSheet({super.key, required this.onAttachmentSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          // مقبض السحب
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Expanded(
            child: GridView.count(
              crossAxisCount: 4,
              mainAxisSpacing: 20,
              crossAxisSpacing: 10,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                _buildAttachmentItem(
                  context,
                  icon: Icons.image_rounded,
                  color: const Color(0xFFAC4DB4),
                  label: "المعرض",
                  onTap: () async {
                    // Navigator.pop(context);
                    final ImagePicker picker = ImagePicker();
                    final XFile? image = await picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (image != null) {
                      onAttachmentSelected('image', {'path': image.path});
                    }
                  },
                ),
                _buildAttachmentItem(
                  context,
                  icon: Icons.camera_alt_rounded,
                  color: const Color(0xFFD32F2F),
                  label: "الكاميرا",
                  onTap: () async {
                    // Navigator.pop(context);
                    final ImagePicker picker = ImagePicker();
                    final XFile? image = await picker.pickImage(
                      source: ImageSource.camera,
                    );
                    if (image != null) {
                      onAttachmentSelected('image', {'path': image.path});
                    }
                  },
                ),
                _buildAttachmentItem(
                  context,
                  icon: Icons.insert_drive_file_rounded,
                  color: const Color(0xFF5E35B1),
                  label: "مستند",
                  onTap: () async {
                    // Navigator.pop(context);
                    FilePickerResult? result = await FilePicker.platform
                        .pickFiles();
                    if (result != null && result.files.single.path != null) {
                      onAttachmentSelected('file', {
                        'path': result.files.single.path!,
                        'name': result.files.single.name,
                        'size': result.files.single.size,
                      });
                    }
                  },
                ),
                _buildAttachmentItem(
                  context,
                  icon: Icons.headphones_rounded,
                  color: const Color(0xFFF57C00),
                  label: "صوتيات",
                  onTap: () async {
                    // Navigator.pop(context);
                    FilePickerResult? result = await FilePicker.platform
                        .pickFiles(type: FileType.audio);
                    if (result != null && result.files.single.path != null) {
                      onAttachmentSelected('file', {
                        'path': result.files.single.path!,
                        'name': result.files.single.name,
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentItem(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
