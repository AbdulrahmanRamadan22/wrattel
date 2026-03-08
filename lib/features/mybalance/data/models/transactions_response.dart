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
  final String? minutes;
  final String? type;
  final String? date;
  final String? time;
  final String? datetime;
  final String? icon;

  TransactionModel({
    this.id,
    this.title,
    this.minutes,
    this.type,
    this.date,
    this.time,
    this.datetime,
    this.icon,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionModelFromJson(json);
}
