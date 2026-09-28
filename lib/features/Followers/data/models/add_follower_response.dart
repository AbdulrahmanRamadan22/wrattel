import 'package:json_annotation/json_annotation.dart';

part 'add_follower_response.g.dart';

@JsonSerializable()
class AddFollowerResponse {
  final bool? success;
  final String? message;

  const AddFollowerResponse({this.success, this.message});

  factory AddFollowerResponse.fromJson(Map<String, dynamic> json) =>
      _$AddFollowerResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AddFollowerResponseToJson(this);
}
