import 'package:intl/intl.dart';

class NotificationsResponse {
  final bool? status;
  final String? message;
  final NotificationsData? data;

  NotificationsResponse({this.status, this.message, this.data});

  factory NotificationsResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return NotificationsResponse(
      status: json['status'] as bool?,
      message: json['message']?.toString(),
      data: rawData is Map
          ? NotificationsData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }
}

class NotificationsData {
  final int? unreadCount;
  final NotificationsList? notifications;
  final NotificationsPagination? pagination;

  NotificationsData({
    this.unreadCount,
    this.notifications,
    this.pagination,
  });

  factory NotificationsData.fromJson(Map<String, dynamic> json) {
    final rawUnread = json['unread_count'];
    final int? unread = rawUnread is int
        ? rawUnread
        : int.tryParse(rawUnread?.toString() ?? '');

    final rawPagination = json['pagination'];
    final pagination = rawPagination is Map
        ? NotificationsPagination.fromJson(
            Map<String, dynamic>.from(rawPagination),
          )
        : null;

    final rawNotifications = json['notifications'];
    NotificationsList? notificationsList;

    if (rawNotifications is List) {
      final items = rawNotifications
          .whereType<Map>()
          .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      final bool hasMore = pagination?.hasMore ??
          (pagination?.nextPageUrl != null &&
              pagination!.nextPageUrl!.isNotEmpty) ||
          (pagination?.currentPage != null &&
              pagination?.lastPage != null &&
              pagination!.currentPage! < pagination.lastPage!);
      notificationsList = NotificationsList(
        currentPage: pagination?.currentPage ?? 1,
        data: items,
        nextPageUrl: pagination?.nextPageUrl ?? (hasMore ? 'has_more' : null),
        total: pagination?.total ?? items.length,
        hasMore: hasMore,
      );
    } else if (rawNotifications is Map) {
      notificationsList = NotificationsList.fromJson(
        Map<String, dynamic>.from(rawNotifications),
      );
    }

    return NotificationsData(
      unreadCount: unread,
      notifications: notificationsList,
      pagination: pagination,
    );
  }
}

class NotificationsPagination {
  final int? currentPage;
  final int? lastPage;
  final int? perPage;
  final int? total;
  final String? nextPageUrl;
  final bool? hasMore;

  NotificationsPagination({
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
    this.nextPageUrl,
    this.hasMore,
  });

  factory NotificationsPagination.fromJson(Map<String, dynamic> json) {
    int? toInt(dynamic v) => v is int ? v : int.tryParse(v?.toString() ?? '');
    bool? toBool(dynamic v) {
      if (v is bool) return v;
      if (v is num) return v != 0;
      if (v is String) {
        final s = v.toLowerCase();
        if (s == 'true' || s == '1') return true;
        if (s == 'false' || s == '0') return false;
      }
      return null;
    }

    return NotificationsPagination(
      currentPage: toInt(json['current_page']),
      lastPage: toInt(json['last_page']),
      perPage: toInt(json['per_page']),
      total: toInt(json['total']),
      nextPageUrl: json['next_page_url']?.toString(),
      hasMore: toBool(json['has_more'] ?? json['has_more_pages']),
    );
  }
}

class NotificationsList {
  final int? currentPage;
  final List<NotificationModel>? data;
  final String? nextPageUrl;
  final int? total;
  final bool? hasMore;

  NotificationsList({
    this.currentPage,
    this.data,
    this.nextPageUrl,
    this.total,
    this.hasMore,
  });

  factory NotificationsList.fromJson(Map<String, dynamic> json) {
    int? toInt(dynamic v) => v is int ? v : int.tryParse(v?.toString() ?? '');
    final rawItems = json['data'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <NotificationModel>[];
    final nextPage = json['next_page_url']?.toString();
    final current = toInt(json['current_page']);
    final last = toInt(json['last_page']);
    final bool hasMore = (nextPage != null && nextPage.isNotEmpty) ||
        (current != null && last != null && current < last);

    return NotificationsList(
      currentPage: current,
      data: items,
      nextPageUrl: nextPage,
      total: toInt(json['total']),
      hasMore: hasMore,
    );
  }
}

class NotificationModel {
  final String? id;
  final String? title;
  final String? message;
  final String? type;
  final String? channelId;
  final String? targetId;
  final String? actionUrl;
  final String? imageUrl;
  final Map<String, dynamic>? payload;
  final bool? isRead;
  final String? createdAt;
  final String? date;
  final String? time;

  NotificationModel({
    this.id,
    this.title,
    this.message,
    this.type,
    this.channelId,
    this.targetId,
    this.actionUrl,
    this.imageUrl,
    this.payload,
    this.isRead,
    this.createdAt,
    this.date,
    this.time,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final rawPayload = json['data'] ?? json['payload'] ?? json['extraData'];
    final Map<String, dynamic>? payloadMap = rawPayload is Map
        ? Map<String, dynamic>.from(rawPayload)
        : null;

    final String? createdAt = json['created_at']?.toString();
    String? date = json['date']?.toString();
    String? time = json['time']?.toString();

    if ((date == null || date.isEmpty) && createdAt != null) {
      final parsed = DateTime.tryParse(createdAt);
      if (parsed != null) {
        final local = parsed.toLocal();
        date = DateFormat('yyyy-MM-dd').format(local);
        time ??= DateFormat('HH:mm').format(local);
      }
    }

    final rawIsRead = json['is_read'];
    final bool isRead = rawIsRead is bool
        ? rawIsRead
        : (rawIsRead is num
            ? rawIsRead != 0
            : (json['read_at'] != null &&
                json['read_at'].toString().isNotEmpty));

    return NotificationModel(
      id: (json['id'] ?? json['notification_id'])?.toString(),
      title: json['title']?.toString(),
      message: (json['message'] ?? json['body'])?.toString(),
      type: (json['type'] ?? payloadMap?['type'])?.toString(),
      channelId: (json['channel_id'] ?? payloadMap?['channel_id'])?.toString(),
      targetId: (json['target_id'] ?? payloadMap?['target_id'])?.toString(),
      actionUrl: (json['action_url'] ?? payloadMap?['action_url'])?.toString(),
      imageUrl: (json['image_url'] ??
              json['image'] ??
              payloadMap?['image_url'] ??
              payloadMap?['image'])
          ?.toString(),
      payload: payloadMap,
      isRead: isRead,
      createdAt: createdAt,
      date: date,
      time: time,
    );
  }

  /// Builds a unified map compatible with [NotificationNavigationService].
  Map<String, dynamic> toDeepLinkData() {
    final map = <String, dynamic>{};
    if (payload != null) {
      map.addAll(payload!);
    }
    if (id != null && id!.isNotEmpty) {
      map.putIfAbsent('notification_id', () => id!);
    }
    if (type != null && type!.isNotEmpty) {
      map.putIfAbsent('type', () => type!);
    }
    if (channelId != null && channelId!.isNotEmpty) {
      map.putIfAbsent('channel_id', () => channelId!);
    }
    if (targetId != null && targetId!.isNotEmpty) {
      map.putIfAbsent('target_id', () => targetId!);
    }
    if (actionUrl != null && actionUrl!.isNotEmpty) {
      map.putIfAbsent('action_url', () => actionUrl!);
    }
    return map;
  }
}

class MarkAsReadResponse {
  final bool? status;
  final String? message;
  final MarkAsReadData? data;

  MarkAsReadResponse({this.status, this.message, this.data});

  factory MarkAsReadResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return MarkAsReadResponse(
      status: json['status'] as bool?,
      message: json['message']?.toString(),
      data: rawData is Map
          ? MarkAsReadData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }
}

class MarkAsReadData {
  final int? unreadCount;

  MarkAsReadData({this.unreadCount});

  factory MarkAsReadData.fromJson(Map<String, dynamic> json) {
    final raw = json['unread_count'];
    return MarkAsReadData(
      unreadCount: raw is int ? raw : int.tryParse(raw?.toString() ?? ''),
    );
  }
}

class DeleteNotificationResponse {
  final bool? status;
  final String? message;
  final DeleteNotificationData? data;

  DeleteNotificationResponse({this.status, this.message, this.data});

  factory DeleteNotificationResponse.fromJson(Map<String, dynamic> json) =>
      DeleteNotificationResponse(
        status: json['status'] as bool?,
        message: json['message']?.toString(),
        data: json['data'] != null && json['data'] is Map
            ? DeleteNotificationData.fromJson(
                Map<String, dynamic>.from(json['data'] as Map),
              )
            : null,
      );
}

class DeleteNotificationData {
  final int? unreadCount;

  DeleteNotificationData({this.unreadCount});

  factory DeleteNotificationData.fromJson(Map<String, dynamic> json) {
    final raw = json['unread_count'];
    return DeleteNotificationData(
      unreadCount: raw is int ? raw : int.tryParse(raw?.toString() ?? ''),
    );
  }
}
