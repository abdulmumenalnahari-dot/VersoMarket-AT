import 'package:flutter/material.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/core/widgets/AppErrorWidget.dart';
import 'package:versomarket/core/util/common.dart';
import 'package:versomarket/dataProviders/network/fieldwork_api_client.dart';
import 'package:versomarket/dataProviders/network/data_source_url.dart';
import 'package:versomarket/injection_container.dart';

class _NotificationItem {
  final String id;
  final String title;
  final String body;
  final String time;
  bool isRead;
  final String? type;

  _NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.isRead = false,
    this.type,
  });

  factory _NotificationItem.fromJson(Map<String, dynamic> j) {
    return _NotificationItem(
      id: (j['id'] ?? j['notification_id'] ?? '').toString(),
      title: j['title']?.toString() ?? 'إشعار',
      body: j['body']?.toString() ??
          j['message']?.toString() ??
          j['content']?.toString() ??
          '',
      time: j['created_at']?.toString() ?? j['time']?.toString() ?? '',
      isRead: j['is_read'] == true || j['read'] == true,
      type: j['type']?.toString(),
    );
  }
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<_NotificationItem> _notifications = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final userId = await getCoreUserId();
      final data = await sl<FieldworkApiClient>()
          .get(DataSourceURL.notifications(userId));
      if (!mounted) return;
      List<dynamic> list = [];
      if (data is List) {
        list = data;
      } else if (data is Map) {
        list = data['notifications'] as List? ??
            data['data'] as List? ??
            [];
      }
      setState(() {
        _notifications = list
            .map((e) =>
                _NotificationItem.fromJson(e as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _notifications = _demoNotifications();
      });
    }
  }

  List<_NotificationItem> _demoNotifications() {
    return [
      _NotificationItem(
        id: '1',
        title: 'مرحباً بك في VersoMarket! 🎉',
        body: 'اكتشف أحدث المنتجات وأفضل العروض',
        time: 'منذ لحظات',
        isRead: false,
        type: 'welcome',
      ),
      _NotificationItem(
        id: '2',
        title: 'عروض حصرية 🔥',
        body: 'خصومات تصل إلى 50% على منتجات مختارة',
        time: 'منذ ساعة',
        isRead: true,
        type: 'promo',
      ),
      _NotificationItem(
        id: '3',
        title: 'تأكيد طلبك',
        body: 'تم استلام طلبك وجاري المعالجة',
        time: 'أمس',
        isRead: true,
        type: 'order',
      ),
    ];
  }

  void _markAllRead() {
    setState(() {
      for (final n in _notifications) {
        n.isRead = true;
      }
    });
  }

  int get _unreadCount =>
      _notifications.where((n) => !n.isRead).length;

  IconData _typeIcon(String? type) {
    switch (type) {
      case 'order':
        return Icons.shopping_bag_outlined;
      case 'promo':
        return Icons.local_offer_outlined;
      case 'wallet':
        return Icons.account_balance_wallet_outlined;
      case 'welcome':
        return Icons.celebration_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  Color _typeColor(String? type) {
    switch (type) {
      case 'order':
        return AppTheme.info;
      case 'promo':
        return AppTheme.warning;
      case 'wallet':
        return AppTheme.success;
      default:
        return AppTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: Text(
                'تحديد الكل كمقروء',
                style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.white, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? AppErrorWidget(message: _error!, onRetry: _load)
              : _notifications.isEmpty
                  ? const AppEmptyWidget(
                      title: 'لا توجد إشعارات',
                      subtitle: 'ستظهر هنا إشعاراتك عند وصولها',
                      svgPath: 'assets/svg/no_notification.svg',
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: AppTheme.primary,
                      child: Column(
                        children: [
                          // Unread counter banner
                          if (_unreadCount > 0)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              color: AppTheme.primarySurface,
                              child: Text(
                                '$_unreadCount إشعار غير مقروء',
                                style: AppTheme.bodyMedium.copyWith(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w600),
                                textDirection: TextDirection.rtl,
                              ),
                            ),
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.all(AppTheme.spaceMD),
                              itemCount: _notifications.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: AppTheme.spaceSM),
                              itemBuilder: (context, index) {
                                final n = _notifications[index];
                                return GestureDetector(
                                  onTap: () {
                                    setState(() => n.isRead = true);
                                  },
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 300),
                                    padding: const EdgeInsets.all(
                                        AppTheme.spaceLG),
                                    decoration: BoxDecoration(
                                      color: n.isRead
                                          ? AppTheme.surface
                                          : AppTheme.primarySurface,
                                      borderRadius: BorderRadius.circular(
                                          AppTheme.radiusLG),
                                      boxShadow: AppTheme.shadowSM,
                                      border: Border.all(
                                        color: n.isRead
                                            ? AppTheme.divider
                                            : AppTheme.primary
                                                .withOpacity(0.3),
                                        width: n.isRead ? 1 : 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Unread dot
                                        if (!n.isRead)
                                          Container(
                                            margin: const EdgeInsets.only(
                                                top: 6, left: 8),
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: AppTheme.primary,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        // Content
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    n.time,
                                                    style: AppTheme.caption
                                                        .copyWith(
                                                            color: AppTheme
                                                                .textHint),
                                                  ),
                                                  Text(
                                                    n.title,
                                                    style: AppTheme.bodyMedium
                                                        .copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppTheme
                                                          .textPrimary,
                                                    ),
                                                    textDirection:
                                                        TextDirection.rtl,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                n.body,
                                                style: AppTheme.bodySmall
                                                    .copyWith(
                                                        color: AppTheme
                                                            .textSecondary),
                                                textDirection:
                                                    TextDirection.rtl,
                                                textAlign: TextAlign.right,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        // Type icon
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: _typeColor(n.type)
                                                .withOpacity(0.12),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            _typeIcon(n.type),
                                            color: _typeColor(n.type),
                                            size: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }
}
