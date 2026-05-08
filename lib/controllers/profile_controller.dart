import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:hudhud/data/datasources/xmpp_data_source.dart';
import 'package:xmpp_stone/xmpp_stone.dart' as xmpp;

class ProfileController extends GetxController {
  final ChatController chatController = Get.find();
  
  var isUploading = false.obs;

  // 1. اختيار الصورة وضغطها ورفعها
  Future<void> changeProfilePicture() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      
      if (image != null) {
        isUploading.value = true;
        
        // أ) ضغط الصورة
        File? compressedFile = await _compressImage(File(image.path));
        
        if (compressedFile != null) {
          // ب) رفع الصورة والحصول على رابط
          final dataSource = Get.find<XmppDataSource>();
          
          final slot = await dataSource.requestUploadSlot(compressedFile.path);
          
          if (slot != null) {
            final putUrl = slot['putUrl']!;
            final getUrl = slot['getUrl']!; // ✅ هذا الرابط الدائم للصورة

            // ج) رفع الملف فعلياً
            bool success = await dataSource.uploadFileToOpenfire(compressedFile.path, putUrl);
            
            if (success) {
              // د) تحديث الـ vCard بالرابط الجديد يدوياً
              await _updateVCardDirectly(getUrl);
              Get.snackbar("نجاح", "تم تحديث الصورة الشخصية");
            } else {
              Get.snackbar("خطأ", "فشل رفع الصورة");
            }
          }
        }
      }
    } catch (e) {
      print("❌ Error changing profile pic: $e");
      Get.snackbar("خطأ", "حدث خطأ غير متوقع: $e");
    } finally {
      isUploading.value = false;
    }
  }

  Future<File?> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath = "${dir.absolute.path}/temp_avatar_${DateTime.now().millisecondsSinceEpoch}.jpg";

    var result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 70,
      minWidth: 500,
      minHeight: 500,
    );

    return result != null ? File(result.path) : null;
  }

  // ✅ دالة التحديث اليدوية (تحل كل مشاكل المكتبة)
  Future<void> _updateVCardDirectly(String imageUrl) async {
    final connection = chatController.xmppService.connection;
    if (connection == null) return;

    // 1. إنشاء IQ Stanza من نوع SET
    final iqStanza = xmpp.IqStanza(xmpp.AbstractStanza.getRandomId(), xmpp.IqStanzaType.SET);
    
    // 2. إنشاء عنصر vCard
    final vCardElement = xmpp.XmppElement();
    vCardElement.name = 'vCard';
    vCardElement.addAttribute(xmpp.XmppAttribute('xmlns', 'vcard-temp'));

    // 3. إضافة حقل DESC وتخزين الرابط داخله
    final descElement = xmpp.XmppElement();
    descElement.name = 'DESC';
    descElement.textValue = imageUrl; // ✅ هنا نضع الرابط كنص

    // يمكننا أيضاً إضافة حقل الصورة (PHOTO) إذا أردنا التوافق التام (اختياري)
    // لكننا سنعتمد على DESC للسرعة كما اتفقنا

    // 4. تركيب العناصر
    vCardElement.addChild(descElement);
    iqStanza.addChild(vCardElement);

    // 5. إرسال الحزمة للسيرفر
    connection.writeStanza(iqStanza);
    print("✅ VCard Update Stanza Sent with URL: $imageUrl");
    
    // تحديث الصورة محلياً في التطبيق فوراً (لتحسين تجربة المستخدم)
    // chatController.currentUserImage.value = imageUrl; 
  }
}