import 'package:flutter/material.dart';

import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationPage extends StatefulWidget {
  final String token;

  const NotificationPage({
    super.key,
    required this.token,
  });

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {

  final NotificationService service = NotificationService();

  List<NotificationModel> notifications = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {

    setState(() {
      loading = true;
    });

    try {

      final data = await service.getNotifications(
        token: widget.token,
      );

      setState(() {
        notifications = data;
      });

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );

    }

    setState(() {
      loading = false;
    });

  }

  Future<void> markRead(NotificationModel notification) async {

    if(notification.isRead){
      return;
    }

    await service.markAsRead(
      token: widget.token,
      id: notification.id,
    );

    loadNotifications();

  }

  Future<void> markAllRead() async{

    await service.markAllRead(
      token: widget.token,
    );

    loadNotifications();

  }

  IconData notificationIcon(String type){

    switch(type){

      case "transaction":
        return Icons.swap_horiz;

      case "float_alert":
        return Icons.account_balance_wallet;

      case "warning":
        return Icons.warning_amber;

      default:
        return Icons.notifications;
    }

  }

  Color notificationColor(String type){

    switch(type){

      case "transaction":
        return Colors.green;

      case "float_alert":
        return Colors.orange;

      case "warning":
        return Colors.red;

      default:
        return Colors.blue;
    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(

        backgroundColor: const Color(0xFF0A2F35),

        title: const Text(
          "Notifications",
          style: TextStyle(color: Colors.white),
        ),

        iconTheme: const IconThemeData(
          color: Colors.white,
        ),

        actions: [

          TextButton(

            onPressed: markAllRead,

            child: const Text(
              "Mark All",
              style: TextStyle(
                color: Colors.white,
              ),
            ),

          )

        ],

      ),

      body: loading

          ? const Center(
              child: CircularProgressIndicator(),
            )

          : notifications.isEmpty

              ? const Center(

                  child: Column(

                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [

                      Icon(
                        Icons.notifications_off,
                        size: 70,
                        color: Colors.grey,
                      ),

                      SizedBox(height: 15),

                      Text(
                        "No Notifications",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      )

                    ],

                  ),

                )

              : RefreshIndicator(

                  onRefresh: loadNotifications,

                  child: ListView.builder(

                    padding: const EdgeInsets.all(15),

                    itemCount: notifications.length,

                    itemBuilder: (context,index){

                      final notification=notifications[index];

                      return Card(

                        elevation: notification.isRead ? 1 : 5,

                        margin: const EdgeInsets.only(bottom: 12),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),

                        child: InkWell(

                          borderRadius: BorderRadius.circular(15),

                          onTap: (){
                            markRead(notification);
                          },

                          child: Padding(

                            padding: const EdgeInsets.all(15),

                            child: Row(

                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [

                                CircleAvatar(

                                  radius: 25,

                                  backgroundColor:
                                      notificationColor(
                                        notification.notificationType,
                                      ).withOpacity(.15),

                                  child: Icon(
                                    notificationIcon(
                                      notification.notificationType,
                                    ),
                                    color: notificationColor(
                                      notification.notificationType,
                                    ),
                                  ),

                                ),

                                const SizedBox(width: 15),

                                Expanded(

                                  child: Column(

                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [

                                      Text(

                                        notification.title,

                                        style: TextStyle(

                                          fontWeight: notification.isRead
                                              ? FontWeight.w500
                                              : FontWeight.bold,

                                          fontSize: 16,

                                        ),

                                      ),

                                      const SizedBox(height: 5),

                                      Text(
                                        notification.message,
                                      ),

                                      const SizedBox(height: 8),

                                      Text(

                                        notification.createdAt,

                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),

                                      ),

                                    ],

                                  ),

                                ),

                                if(!notification.isRead)

                                Container(

                                  width: 12,

                                  height: 12,

                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),

                                )

                              ],

                            ),

                          ),

                        ),

                      );

                    },

                  ),

                ),

    );

  }

}