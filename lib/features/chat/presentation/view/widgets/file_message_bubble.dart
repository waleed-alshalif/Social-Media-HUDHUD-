// lib/features/chat/presentation/view/widgets/file_message_bubble.dart

import 'dart:io';
import 'dart:math'; // ✅ ضروري جداً للعمليات الحسابية (log, pow)
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/material.dart';
import 'package:hudhud/domain/entities/message.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
import 'package:hudhud/core/utils/custom_snackbar.dart';
import 'package:permission_handler/permission_handler.dart';

class FileMessageBubble extends StatefulWidget {
  final FileContent content;
  final bool isSender;

  const FileMessageBubble({
    super.key,
    required this.content,
    required this.isSender,
  });

  @override
  State<FileMessageBubble> createState() => _FileMessageBubbleState();
}

class _FileMessageBubbleState extends State<FileMessageBubble> {
  bool isDownloading = false;
  bool isFileExists = false;
  String? localFilePath;

  @override
  void initState() {
    super.initState();
    _checkFileExistence();
  }

  Future<String> getPublicDownloadPath() async {
    Directory? directory;
    try {
      if (Platform.isAndroid) {
        // 1. نحاول إنشاء مجلد Hudhud الخاص بك
        directory = Directory('/storage/emulated/0/Download/Hudhud');
        if (!await directory.exists()) {
          await directory.create(recursive: true);
        }
      } else {
        // للآيفون
        directory = await getApplicationDocumentsDirectory();
      }
    } catch (e) {
      // 2. إذا منع النظام إنشاء المجلد الفرعي، نحفظ في مجلد التنزيلات الرئيسي مباشرة
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
      } else {
        directory = await getTemporaryDirectory();
      }
    }
    return directory!.path;
  }

  String _getFileName() {
    if (widget.content.fileName.isNotEmpty) {
      return widget.content.fileName;
    }
    // الاعتماد على الرابط لاستخراج الاسم حتى لا يتغير عند كل عملية فحص
    final uri = Uri.tryParse(widget.content.url);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.last;
    }
    return 'file_${widget.content.url.hashCode}';
  }

  Future<void> _checkFileExistence() async {
    // 1. فحص محلي
    if (!widget.content.url.startsWith('http')) {
      final file = File(widget.content.url);
      if (file.existsSync()) {
        if (!mounted) return;
        setState(() {
          isFileExists = true;
          localFilePath = widget.content.url;
        });
      }
      return;
    }

    // 2. فحص التحميلات (✅ تم التصحيح ليبحث في نفس مسار الحفظ)
    try {
      final dirPath = await getPublicDownloadPath();
      if (!mounted) return;

      final fileName = _getFileName();
      final savePath = "$dirPath/$fileName";

      if (File(savePath).existsSync()) {
        if (!mounted) return;
        setState(() {
          isFileExists = true;
          localFilePath = savePath;
        });
      }
    } catch (e) {
      // تجاهل
    }
  }

  Future<void> _handleTap() async {
    if (isDownloading) return;

    if (isFileExists && localFilePath != null) {
      final result = await OpenFile.open(localFilePath);
      if (result.type != ResultType.done) {
        _showError("لا يمكن فتح هذا الملف");
      }
      return;
    }

    // التحقق من الصلاحيات قبل التنزيل
    bool hasPermission = await _requestStoragePermission();
    if (!hasPermission) {
      _showError("يجب منح صلاحية التخزين لتنزيل الملف");
      return;
    }

    await _downloadFile();
  }

  Future<bool> _requestStoragePermission() async {
    if (!Platform.isAndroid) return true;

    // 1. اطلب الصلاحية (ستظهر نافذة في أندرويد 12 وما دون)
    var status = await Permission.storage.request();

    // 2. إذا وافق المستخدم (أندرويد 12 وما دون)
    if (status.isGranted) {
      return true;
    }

    // 3. 🚨 السحر هنا لأندرويد 13+ 🚨
    // في أندرويد 13 فما فوق، هذه الصلاحية تم إلغاؤها وترد دائماً بـ "مرفوض نهائياً".
    // لكن أندرويد 13 يسمح بالحفظ في مجلد Download بدون صلاحيات! لذا نسمح بالمرور.
    if (status.isPermanentlyDenied) {
      return true;
    }

    // 4. المستخدم رفض الصلاحية صراحةً (في أندرويد 12 وما دون)
    return false;
  }

  Future<void> _downloadFile() async {
    if (!mounted) return;
    setState(() => isDownloading = true);

    try {
      final dirPath = await getPublicDownloadPath();
      // ✅ استخدام نفس دالة توليد الاسم
      final fileName = _getFileName();
      final savePath = "$dirPath/$fileName";

      final dio = Dio();
      (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
        final client = HttpClient();
        client.badCertificateCallback = (cert, host, port) => true;
        return client;
      };

      await dio.download(widget.content.url, savePath);

      if (mounted) {
        setState(() {
          isDownloading = false;
          isFileExists = true;
          localFilePath = savePath;
        });
      }
    } catch (e) {
      print("Download Error: $e");
      _showError("فشل التحميل، تحقق من الشبكة");
      if (mounted) setState(() => isDownloading = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    CustomSnackBar.showError(context: context, message: msg);
  }

  // ✅ دالة التنسيق المصححة (تحول الرقم الطويل إلى MB/KB)
  String _formatFileSize(dynamic size) {
    if (size == null || size == '') return '';

    // إذا كان النص يحتوي بالفعل على الوحدة (MB, KB) نعيده كما هو
    if (size is String && (size.contains('KB') || size.contains('MB'))) {
      return size;
    }

    int bytes = 0;
    try {
      if (size is int)
        bytes = size;
      else if (size is double)
        bytes = size.toInt();
      else if (size is String)
        bytes = int.tryParse(size) ?? 0;
    } catch (e) {
      return '';
    }

    if (bytes <= 0) return "";

    // المعادلة الرياضية للتحويل
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    var i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(1)} ${suffixes[i]}';
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.isSender
        ? AppColors.chatButtonsender(context)
        : AppColors.chatButtonresive(context);

    final textColor = widget.isSender
        ? AppColors.chatTextSender(context)
        : AppColors.chatTextReceiver(context);

    // ✅ استدعاء دالة التنسيق هنا
    String fileSizeStr = _formatFileSize(widget.content.fileSize);

    return GestureDetector(
      onTap: _handleTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        width: 260,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.border(context).withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            _buildFileIcon(context, textColor),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // اسم الملف
                  Text(
                    widget.content.fileName.isNotEmpty
                        ? widget.content.fileName
                        : 'ملف مرفق',
                    style: AppTextStyles.medium14(
                      context,
                    ).copyWith(color: textColor, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  const SizedBox(height: 4),

                  // الحالة + الحجم
                  Row(
                    children: [
                      Text(
                        isDownloading
                            ? 'جاري التحميل...'
                            : (isFileExists ? 'انقر للفتح' : 'انقر للتنزيل'),
                        style: AppTextStyles.regular12(context).copyWith(
                          color: textColor.withOpacity(0.7),
                          fontSize: 10,
                        ),
                      ),
                      // ✅ عرض الحجم المنسق
                      if (!isDownloading && fileSizeStr.isNotEmpty)
                        Text(
                          " • $fileSizeStr",
                          style: AppTextStyles.regular12(context).copyWith(
                            color: textColor.withOpacity(0.7),
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileIcon(BuildContext context, Color color) {
    if (isDownloading) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(color: color, strokeWidth: 3),
            ),
            Icon(Icons.close, color: color, size: 20),
          ],
        ),
      );
    }

    if (isFileExists || widget.isSender) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.insert_drive_file_rounded,
          color: widget.isSender ? Colors.white : AppColors.iconColor(context),
          size: 24,
        ),
      );
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Icon(Icons.arrow_downward_rounded, color: color, size: 24),
    );
  }
}
