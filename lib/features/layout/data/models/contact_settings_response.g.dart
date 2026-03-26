// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_settings_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactSettingsResponse _$ContactSettingsResponseFromJson(
  Map<String, dynamic> json,
) => ContactSettingsResponse(
  status: json['status'] as bool?,
  data: json['data'] == null
      ? null
      : ContactData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ContactSettingsResponseToJson(
  ContactSettingsResponse instance,
) => <String, dynamic>{'status': instance.status, 'data': instance.data};

ContactData _$ContactDataFromJson(Map<String, dynamic> json) => ContactData(
  email: json['email'] as String?,
  phone: json['phone'] as String?,
);

Map<String, dynamic> _$ContactDataToJson(ContactData instance) =>
    <String, dynamic>{'email': instance.email, 'phone': instance.phone};
