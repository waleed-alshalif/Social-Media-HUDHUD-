import 'dart:io';
import 'package:path_provider/path_provider.dart';

// دالة ذكية لإنشاء المسار حسب النوع
Future<String> getPublicDownloadPath(String fileType) async {
  Directory? directory;
  String folderName = "Hudhud"; // اسم المجلد الرئيسي

  // تحديد اسم المجلد الفرعي بناءً على النوع
  String subFolder;
  switch (fileType) {
    case 'image':
      subFolder = "Images";
      break;
    case 'video':
      subFolder = "Videos";
      break;
    case 'voice': // للصوتيات المسجلة
    case 'audio': // للملفات الصوتية
      subFolder = "Audio";
      break;
    case 'document':
    case 'file':
    default:
      subFolder = "Documents";
      break;
  }

  try {
    if (Platform.isAndroid) {
      // المحاولة الأولى: الحفظ في المسار العام الظاهر
      directory = Directory('/storage/emulated/0/$folderName/$subFolder');
    } else {
      // للآيفون
      final docDir = await getApplicationDocumentsDirectory();
      directory = Directory('${docDir.path}/$folderName/$subFolder');
    }

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
  } catch (e) {
    // خطة بديلة: الحفظ في المستندات إذا فشل الوصول للمسار العام
    final docDir = await getApplicationDocumentsDirectory();
    directory = Directory('${docDir.path}/$folderName/$subFolder');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
  }
  return directory!.path;
}