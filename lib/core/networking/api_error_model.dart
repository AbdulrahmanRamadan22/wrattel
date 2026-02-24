import 'dart:developer';

import 'package:json_annotation/json_annotation.dart';

part 'api_error_model.g.dart';

@JsonSerializable()
class ApiErrorModel {
  final String? status;
  final String? message;

  @JsonKey(name: 'data')
  final List<dynamic>? errors;

  const ApiErrorModel({
    this.status,
    this.message,
    this.errors,
  });

  factory ApiErrorModel.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorModelFromJson(json);

  Map<String, dynamic> toJson() => _$ApiErrorModelToJson(this);

  /// Returns a human-readable error message.
  /// Falls back to [message] if [errors] is null or empty.
  String getErrorMessage() {
    if (errors == null || errors!.isEmpty) {
      return message ?? 'Unknown error occurred';
    }

    final errorMessages = errors!.join('\n');
    log('ApiErrorModel errors: $errorMessages');
    return errorMessages;
  }
}