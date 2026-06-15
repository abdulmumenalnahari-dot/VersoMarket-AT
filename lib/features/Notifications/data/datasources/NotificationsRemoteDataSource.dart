import 'package:versomarket/dataProviders/network/fieldwork_api_client.dart';
import 'package:versomarket/dataProviders/network/data_source_url.dart';

class NotificationModel {
  final int id;
  final String title;
  final String body;
  final String? createdAt;
  final bool isRead;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    this.createdAt,
    this.isRead = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: (json['id'] ?? 0) as int,
      title: json['title']?.toString() ?? json['subject']?.toString() ?? '',
      body: json['body']?.toString() ??
          json['message']?.toString() ??
          json['content']?.toString() ??
          '',
      createdAt: json['created_at']?.toString() ?? json['date']?.toString(),
      isRead: json['is_read'] == true || json['read'] == true,
    );
  }
}

abstract class NotificationsRemoteDataSource {
  Future<List<NotificationModel>> getNotifications(int userId);
}

class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  final FieldworkApiClient apiClient;

  NotificationsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<NotificationModel>> getNotifications(int userId) async {
    final data = await apiClient.get(DataSourceURL.notifications(userId));
    if (data == null) return []; // 404 or empty
    final List<dynamic> list = data is List
        ? data
        : (data['notifications'] as List<dynamic>? ?? []);
    return list
        .map((item) =>
            NotificationModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
