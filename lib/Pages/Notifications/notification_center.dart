import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Helper/database_helper.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/noti.dart';
import 'package:lsc/Pages/Notifications/notification_item.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/notification_service.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:provider/provider.dart';

import '../../Helper/noti_repository.dart';
import '../../Providers/ui_provider.dart';

class NotificationCenter extends StatefulWidget {
  const NotificationCenter({super.key});

  @override
  State<NotificationCenter> createState() => _NotificationCenterState();
}

class _NotificationCenterState extends State<NotificationCenter> {
  List<Noti> notifications = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final databaseHelper = DatabaseHelper.instance;
    await databaseHelper.database;
    final notiRepository = NotiRepository(databaseHelper: databaseHelper);
    NotificationService notificationService = NotificationService(
      notiRepository: notiRepository,
    );
    await notificationService.refreshNotifications();
    final loadedNotis = await notificationService.getNotifications();
    setState(() {
      notifications = loadedNotis;
      isLoading = false;
    });
  }

  Future<void> _markAsRead(Noti noti) async {
    final databaseHelper = DatabaseHelper.instance;
    await databaseHelper.database;
    final notiRepository = NotiRepository(databaseHelper: databaseHelper);
    NotificationService notificationService = NotificationService(
      notiRepository: notiRepository,
    );
    await notificationService.refreshNotifications();

    await notificationService.markNotificationAsRead(noti.name);
    setState(() {
      noti.isRead = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    // notifications.forEach((e) {
    //   print("${e.name} : ${e.isRead}");
    // });
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Directionality(
            textDirection:
                uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localizations.translate("notifications"),
                  style: TextStyle(
                    color: customColors.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Icon(
                      PhosphorIcons.x_bold,
                      color: customColors.primaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: customColors.primaryText,
                  ),
                )
              : ListView.builder(
                  scrollDirection: Axis.vertical,
                  itemCount: notifications.length,
                  cacheExtent: 9999,
                  padding: const EdgeInsets.all(0),
                  itemBuilder: (BuildContext context, int index) {
                    return GestureDetector(
                      onTap: () async {},
                      child: NotificationItem(
                        item: notifications[index],
                      ),
                    );
                  },
                ),
        )
      ],
    );
  }
}
