import 'package:firebase_database/firebase_database.dart';
import '../../../notifications/providers/notifications_provider.dart';
import '../../../settings/providers/settings_provider.dart';
import '../../providers/admin_provider.dart';

/// Controller xử lý nghiệp vụ phát sóng thông báo ứng dụng
class AdminNotificationsController {
  final AdminProvider adminProvider;
  final NotificationsProvider notificationsProvider;
  final SettingsProvider settingsProvider;

  AdminNotificationsController({
    required this.adminProvider,
    required this.notificationsProvider,
    required this.settingsProvider,
  });

  String get selectedType => adminProvider.selectedNotifType;
  List<Map<String, dynamic>> get broadcastHistory =>
      adminProvider.broadcastNotifications;

  void setSelectedType(String type) {
    adminProvider.setSelectedNotifType(type);
  }

  bool broadcast({
    required String title,
    required String body,
    required String type,
  }) {
    if (title.trim().isEmpty || body.trim().isEmpty) return false;

    // 1. Lưu vào lịch sử Admin
    adminProvider.broadcastNotification(
      title: title.trim(),
      body: body.trim(),
      type: type,
    );

    // 2. Phát lên Firebase để MỌI thiết bị của người dùng đều nhận được
    final notifType = type == 'Tin nóng' ? 'breaking' : 'news';
    String? broadcastId;
    try {
      final ref = FirebaseDatabase.instance.ref('broadcasts').push();
      broadcastId = ref.key == null ? null : 'bc_${ref.key}';
      ref.set({
        'title': title.trim(),
        'body': body.trim(),
        'type': notifType,
        'createdAt': DateTime.now().toIso8601String(),
      }).catchError((_) {});
    } catch (_) {}

    // 3. Hiện ngay trên máy Admin (cùng id nên không bị trùng khi nhận lại từ Firebase)
    notificationsProvider.addNotification(
      title: title.trim(),
      body: body.trim(),
      type: notifType,
      id: broadcastId,
    );

    return true;
  }

  bool get isBreakingNewsAllowed => settingsProvider.breakingNewsNotif;
}
