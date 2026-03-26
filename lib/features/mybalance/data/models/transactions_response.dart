import 'package:json_annotation/json_annotation.dart';

part 'transactions_response.g.dart';

@JsonSerializable()
class TransactionsResponse {
  final bool? status;
  final String? message;
  final List<TransactionModel>? data;

  TransactionsResponse({this.status, this.message, this.data});

  factory TransactionsResponse.fromJson(Map<String, dynamic> json) =>
      _$TransactionsResponseFromJson(json);
}

@JsonSerializable()
class TransactionModel {
  final int? id;
  final String? title;
  final String? subtitle;
  final String? minutes;
  final String? type;
  final String? datetime;
  @JsonKey(name: 'icon_type')
  final String? iconType;

  TransactionModel({
    this.id,
    this.title,
    this.subtitle,
    this.minutes,
    this.type,
    this.datetime,
    this.iconType,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionModelFromJson(json);
}
