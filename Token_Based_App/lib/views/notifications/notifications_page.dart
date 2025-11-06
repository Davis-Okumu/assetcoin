import 'package:flutter/material.dart';
import '../../controllers/notification_controller.dart';
import '../../widgets/cards/notification_card.dart';
import '../../widgets/empty_states/empty_notification_state.dart';
import 'notification_detail_page.dart';
import 'package:provider/provider.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  String selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    // Load notifications on page init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationController>().fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NotificationController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                selectedFilter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'All', child: Text('All')),
              const PopupMenuItem(value: 'System', child: Text('System')),
              const PopupMenuItem(value: 'Trading', child: Text('Trading')),
              const PopupMenuItem(value: 'Wallet', child: Text('Wallet')),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.fetchNotifications(),
        child: controller.isLoading
            ? const Center(child: CircularProgressIndicator())
            : controller.notifications.isEmpty
            ? const EmptyNotificationState()
            : ListView.builder(
                itemCount: controller.notifications.length,
                itemBuilder: (context, index) {
                  final notification = controller.notifications[index];
                  if (selectedFilter != 'All' &&
                      notification.type.toLowerCase() !=
                          selectedFilter.toLowerCase()) {
                    return const SizedBox.shrink();
                  }
                  return NotificationCard(
                    notification: notification,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NotificationDetailPage(
                            notification: notification,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}
