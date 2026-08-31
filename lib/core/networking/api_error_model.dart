import 'dart:developer';

import 'package:json_annotation/json_annotation.dart';

part 'api_error_model.g.dart';

@JsonSerializable()
class ApiErrorModel {
  final String? status;
  final String? message;

  @JsonKey(name: 'errors')
  final Map<String, dynamic>? errors;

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
      final msg = message ?? 'حدث خطأ غير متوقع';
      final lower = msg.toLowerCase();
      if (lower.contains('too many attempts') ||
          lower.contains('too many requests') ||
          lower.contains('throttle')) {
        return 'تم تجاوز الحد المسموح به من الطلبات، يرجى الانتظار قليلاً والمحاولة مرة أخرى.';
      }
      return msg;
    }

    final errorMessages = errors!.values
        .expand((e) => e is List ? e : [e])
        .join('\n');

    log('ApiErrorModel errors: $errorMessages');
    return errorMessages;
  }
}