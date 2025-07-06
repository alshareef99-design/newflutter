import 'package:lsc/Models/noti.dart';
import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';

class NotiRepository {
  final DatabaseHelper databaseHelper;

  NotiRepository({required this.databaseHelper});

  Future<int> insertNoti(Noti noti) async {
    final db = await databaseHelper.database;
    return await db.insert(
      'notifications',
      {
        'name': noti.name,
        'owner': noti.owner,
        'subject': noti.subject,
        'type': noti.type,
        'documentType': noti.documentType,
        'documentName': noti.documentName,
        'creation': noti.creation,
        'isRead': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<int> getUnreadCount() async {
    final db = await databaseHelper.database;
    final count = Sqflite.firstIntValue(await db
        .rawQuery('SELECT COUNT(*) FROM notifications WHERE isRead = 0'));
    return count ?? 0;
  }

  Future<int> markAllAsRead() async {
    final db = await databaseHelper.database;
    return await db.update(
      'notifications',
      {'isRead': 1},
      where: 'isRead = ?',
      whereArgs: [0],
    );
  }

  Future<List<Noti>> getAllNotis() async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('notifications');

    return List.generate(maps.length, (i) {
      return Noti(
        name: maps[i]['name'],
        owner: maps[i]['owner'],
        subject: maps[i]['subject'],
        type: maps[i]['type'],
        documentType: maps[i]['documentType'],
        documentName: maps[i]['documentName'],
        creation: maps[i]['creation'],
        isRead: maps[i]['isRead'] == 1,
      );
    });
  }

  Future<List<Noti>> getUnreadNotis() async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notifications',
      where: 'isRead = ?',
      whereArgs: [0],
    );
    return List.generate(maps.length, (i) {
      return Noti(
        name: maps[i]['name'],
        owner: maps[i]['owner'],
        subject: maps[i]['subject'],
        type: maps[i]['type'],
        documentType: maps[i]['documentType'],
        documentName: maps[i]['documentName'],
        creation: maps[i]['creation'],
        isRead: false,
      );
    });
  }

  Future<int> markAsRead(String name) async {
    final db = await databaseHelper.database;
    return await db.update(
      'notifications',
      {'isRead': 1},
      where: 'name = ?',
      whereArgs: [name],
    );
  }

  Future<int> clearAllNotis() async {
    final db = await databaseHelper.database;
    return await db.delete('notifications');
  }

  Future<int> insertOrUpdateNotis(List<Noti> notis) async {
    final db = await databaseHelper.database;
    final batch = db.batch();

    // First get existing notifications to preserve read status
    final Map<String, bool> existingReadStatus = {};
    final List<Map<String, dynamic>> existingNotis =
        await db.query('notifications');

    for (final noti in existingNotis) {
      existingReadStatus[noti['name'] as String] = noti['isRead'] == 1;
    }

    for (final noti in notis) {
      // If notification already exists, preserve its read status
      final isRead = existingReadStatus.containsKey(noti.name)
          ? existingReadStatus[noti.name]!
              ? 1
              : 0
          : 0; // Default to unread for new notifications

      batch.insert(
        'notifications',
        {
          'name': noti.name,
          'owner': noti.owner,
          'subject': noti.subject,
          'type': noti.type,
          'documentType': noti.documentType,
          'documentName': noti.documentName,
          'creation': noti.creation,
          'isRead': isRead,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    final results = await batch.commit();
    return results.length;
  }
}
