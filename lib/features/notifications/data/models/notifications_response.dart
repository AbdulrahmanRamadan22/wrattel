import 'package:json_annotation/json_annotation.dart';

part 'notifications_response.g.dart';

@JsonSerializable()
class NotificationsResponse {
  final bool? status;
  final String? message;
  final NotificationsData? data;

  NotificationsResponse({this.status, this.message, this.data});

  factory NotificationsResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationsResponseFromJson(json);
}

@JsonSerializable()
class NotificationsData {
  @JsonKey(name: 'unread_count')
  final int? unreadCount;
  final NotificationsList? notifications;

  NotificationsData({this.unreadCount, this.notifications});

  factory NotificationsData.fromJson(Map<String, dynamic> json) =>
      _$NotificationsDataFromJson(json);
}

@JsonSerializable()
class NotificationsList {
  @JsonKey(name: 'current_page')
  final int? currentPage;
  final List<NotificationModel>? data;
  @JsonKey(name: 'next_page_url')
  final String? nextPageUrl;
  final int? total;

  NotificationsList({this.currentPage, this.data, this.nextPageUrl, this.total});

  factory NotificationsList.fromJson(Map<String, dynamic> json) =>
      _$NotificationsListFromJson(json);
}

@JsonSerializable()
class NotificationModel {
  final String? id;
  final String? title;
  final String? message;
  final String? type;
  final Map<String, dynamic>? payload;
  @JsonKey(name: 'is_read')
  final bool? isRead;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  final String? date;
  final String? time;

  NotificationModel({
    this.id,
    this.title,
    this.message,
    this.type,
    this.payload,
    this.isRead,
    this.createdAt,
    this.date,
    this.time,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);
}

@JsonSerializable()
class MarkAsReadResponse {
  final bool? status;
  final String? message;
  final MarkAsReadData? data;

  MarkAsReadResponse({this.status, this.message, this.data});

  factory MarkAsReadResponse.fromJson(Map<String, dynamic> json) =>
      _$MarkAsReadResponseFromJson(json);
}

@JsonSerializable()
class MarkAsReadData {
  @JsonKey(name: 'unread_count')
  final int? unreadCount;

  MarkAsReadData({this.unreadCount});

  factory MarkAsReadData.fromJson(Map<String, dynamic> json) =>
      _$MarkAsReadDataFromJson(json);
}

class DeleteNotificationResponse {
  final bool? status;
  final String? message;
  final DeleteNotificationData? data;

  DeleteNotificationResponse({this.status, this.message, this.data});

  factory DeleteNotificationResponse.fromJson(Map<String, dynamic> json) =>
      DeleteNotificationResponse(
        status: json['status'] as bool?,
        message: json['message'] as String?,
        data: json['data'] != null && json['data'] is Map<String, dynamic>
            ? DeleteNotificationData.fromJson(json['data'] as Map<String, dynamic>)
            : null,
      );
}

class DeleteNotificationData {
  final int? unreadCount;

  DeleteNotificationData({this.unreadCount});

  factory DeleteNotificationData.fromJson(Map<String, dynamic> json) =>
      DeleteNotificationData(
        unreadCount: json['unread_count'] as int?,
      );
}
