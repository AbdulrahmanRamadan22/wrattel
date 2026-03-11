import 'package:json_annotation/json_annotation.dart';

part 'contact_settings_response.g.dart';

@JsonSerializable()
class ContactSettingsResponse {
  final bool? status;
  final ContactData? data;

  ContactSettingsResponse({this.status, this.data});

  factory ContactSettingsResponse.fromJson(Map<String, dynamic> json) =>
      _$ContactSettingsResponseFromJson(json);
}

@JsonSerializable()
class ContactData {
  final String? email;
  final String? phone;

  ContactData({this.email, this.phone});

  factory ContactData.fromJson(Map<String, dynamic> json) =>
      _$ContactDataFromJson(json);
}
