// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationsResponse _$NotificationsResponseFromJson(
  Map<String, dynamic> json,
) => NotificationsResponse(
  status: json['status'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : NotificationsData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$NotificationsResponseToJson(
  NotificationsResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'data': instance.data,
};

NotificationsData _$NotificationsDataFromJson(Map<String, dynamic> json) =>
    NotificationsData(
      unreadCount: (json['unread_count'] as num?)?.toInt(),
      notifications: json['notifications'] == null
          ? null
          : NotificationsList.fromJson(
              json['notifications'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$NotificationsDataToJson(NotificationsData instance) =>
    <String, dynamic>{
      'unread_count': instance.unreadCount,
      'notifications': instance.notifications,
    };

NotificationsList _$NotificationsListFromJson(Map<String, dynamic> json) =>
    NotificationsList(
      currentPage: (json['current_page'] as num?)?.toInt(),
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextPageUrl: json['next_page_url'] as String?,
      total: (json['total'] as num?)?.toInt(),
    );

Map<String, dynamic> _$NotificationsListToJson(NotificationsList instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'data': instance.data,
      'next_page_url': instance.nextPageUrl,
      'total': instance.total,
    };

NotificationModel _$NotificationModelFromJson(Map<String, dynamic> json) =>
    NotificationModel(
      id: json['id'] as String?,
      title: json['title'] as String?,
      message: json['message'] as String?,
      type: json['type'] as String?,
      payload: json['payload'] as Map<String, dynamic>?,
      isRead: json['is_read'] as bool?,
      createdAt: json['created_at'] as String?,
      date: json['date'] as String?,
      time: json['time'] as String?,
    );

Map<String, dynamic> _$NotificationModelToJson(NotificationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'message': instance.message,
      'type': instance.type,
      'payload': instance.payload,
      'is_read': instance.isRead,
      'created_at': instance.createdAt,
      'date': instance.date,
      'time': instance.time,
    };

MarkAsReadResponse _$MarkAsReadResponseFromJson(Map<String, dynamic> json) =>
    MarkAsReadResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : MarkAsReadData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MarkAsReadResponseToJson(MarkAsReadResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

MarkAsReadData _$MarkAsReadDataFromJson(Map<String, dynamic> json) =>
    MarkAsReadData(unreadCount: (json['unread_count'] as num?)?.toInt());

Map<String, dynamic> _$MarkAsReadDataToJson(MarkAsReadData instance) =>
    <String, dynamic>{'unread_count': instance.unreadCount};
