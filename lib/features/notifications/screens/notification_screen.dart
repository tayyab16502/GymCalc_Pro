import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/sync_service.dart';
import '../../../../main.dart';
import '../../../../models/app_notification_entity.dart';

final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  final dbService = ref.read(localDbProvider);
  return await dbService.getUnreadNotificationCount();
});

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<AppNotificationEntity> _allNotifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _markAllAsRead();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    final db = ref.read(localDbProvider);
    final notifications = await db.getAllNotifications();
    if (mounted) {
      setState(() {
        _allNotifications = notifications;
        _isLoading = false;
      });
    }
  }

  Future<void> _markAllAsRead() async {
    final db = ref.read(localDbProvider);
    await db.markAllNotificationsAsRead();
    await _loadNotifications();
    ref.invalidate(unreadNotificationCountProvider);
  }

  Future<void> _markAsRead(int id) async {
    final db = ref.read(localDbProvider);
    await db.markNotificationAsRead(id);
    await _loadNotifications();
    ref.invalidate(unreadNotificationCountProvider);
  }

  String _formatDateGroup(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final targetDate = DateTime(date.year, date.month, date.day);

    if (targetDate == today) {
      return 'Today';
    } else if (targetDate == yesterday) {
      return 'Yesterday';
    } else {
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final syncState = ref.watch(syncProvider);

    List<AppNotificationEntity> filteredNotifications = _allNotifications.where((n) {
      if (_searchQuery.isEmpty) return true;
      final dateGroup = _formatDateGroup(n.date).toLowerCase();
      return dateGroup.contains(_searchQuery) || n.title.toLowerCase().contains(_searchQuery);
    }).toList();

    Map<String, List<AppNotificationEntity>> groupedNotifications = {};
    for (var n in filteredNotifications) {
      final group = _formatDateGroup(n.date);
      if (!groupedNotifications.containsKey(group)) {
        groupedNotifications[group] = [];
      }
      groupedNotifications[group]!.add(n);
    }

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Notifications', style: TextStyle(color: context.text, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                if (_allNotifications.any((n) => !n.isRead))
                  TextButton(
                    onPressed: _markAllAsRead,
                    child: Text('Mark all as read', style: TextStyle(color: context.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(16)),
              child: TextField(
                controller: _searchController,
                style: TextStyle(color: context.text, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Search by date or keyword...',
                  hintStyle: TextStyle(color: context.textSecondary, fontSize: 14),
                  prefixIcon: Icon(Icons.search_rounded, color: context.textSecondary, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                    icon: Icon(Icons.close_rounded, color: context.textSecondary, size: 20),
                    onPressed: () {
                      _searchController.clear();
                      FocusScope.of(context).unfocus();
                    },
                  )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: context.primary, strokeWidth: 3))
                : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              physics: const BouncingScrollPhysics(),
              children: [
                if (!syncState.isComplete)
                  Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.primary.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.cloud_sync_rounded, color: context.primary, size: 22),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                syncState.isSyncing ? 'Syncing Assets...' : 'Sync Paused',
                                style: TextStyle(color: context.text, fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                            ),
                            Text(
                              '${(syncState.progress * 100).toStringAsFixed(0)}%',
                              style: TextStyle(color: context.primary, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: syncState.progress,
                            backgroundColor: context.bg,
                            valueColor: AlwaysStoppedAnimation<Color>(context.primary),
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Downloading exercise guides for offline use. You can still use the app.',
                          style: TextStyle(color: context.textSecondary, fontSize: 12, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                if (groupedNotifications.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: Column(
                        children: [
                          Icon(Icons.notifications_none_rounded, size: 60, color: context.textSecondary.withOpacity(0.3)),
                          const SizedBox(height: 16),
                          Text('No notifications yet', style: TextStyle(color: context.textSecondary, fontSize: 16, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
                for (var group in groupedNotifications.keys) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12, top: 8, left: 4),
                    child: Text(group, style: TextStyle(color: context.textSecondary, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                  ),
                  ...groupedNotifications[group]!.map((notification) => _buildNotificationItem(notification)).toList(),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(AppNotificationEntity notification) {
    return GestureDetector(
      onTap: () {
        if (!notification.isRead) {
          _markAsRead(notification.id);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notification.isRead ? context.surface.withOpacity(0.4) : context.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: notification.isRead ? Colors.transparent : context.primary.withOpacity(0.1),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: notification.isRead ? context.bg.withOpacity(0.5) : Color(notification.colorValue).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                IconData(notification.iconCode, fontFamily: 'MaterialIcons'),
                color: notification.isRead ? context.textSecondary.withOpacity(0.5) : Color(notification.colorValue),
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            color: notification.isRead ? context.textSecondary : context.text,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(color: context.primary, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notification.description,
                    style: TextStyle(
                      color: notification.isRead ? context.textSecondary.withOpacity(0.5) : context.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}