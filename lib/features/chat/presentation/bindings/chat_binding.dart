// lib/features/chat/presentation/bindings/chat_binding.dart

import 'package:get/get.dart';
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:hudhud/core/Service/xmpp_service.dart';

class ChatBinding extends Bindings {
  @override
  void dependencies() {
    // بما أننا قمنا بحقن XmppService في main.dart، يمكننا العثور عليها هنا
    // ولكن للتأكد، لا بأس من تركها إذا لم تكن محقونة
    if (!Get.isRegistered<XmppService>()) {
       Get.put(XmppService(), permanent: true);
    }
    
    // ❌ تم حذف ChatRepositoryImpl و UseCases لأننا انتقلنا لاستخدام XmppDataSource مباشرة

    // ✅ تحديث ChatController: نمرر فقط xmppService
    Get.put(ChatController(
      xmppService: Get.find<XmppService>(),
    ));
  }
}