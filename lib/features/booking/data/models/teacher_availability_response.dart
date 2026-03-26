import 'package:json_annotation/json_annotation.dart';

part 'teacher_availability_response.g.dart';

@JsonSerializable()
class TeacherAvailabilityResponse {
  final bool? status;
  final String? message;
  final AvailabilityData? data;

  TeacherAvailabilityResponse({this.status, this.message, this.data});

  factory TeacherAvailabilityResponse.fromJson(Map<String, dynamic> json) =>
      _$TeacherAvailabilityResponseFromJson(json);
}

@JsonSerializable()
class AvailabilityData {
  @JsonKey(fromJson: _calendarFromJson)
  final Map<String, List<Slot>>? calendar;
  final AvailabilityPagination? pagination;

  AvailabilityData({this.calendar, this.pagination});

  factory AvailabilityData.fromJson(Map<String, dynamic> json) =>
      _$AvailabilityDataFromJson(json);

  static Map<String, List<Slot>>? _calendarFromJson(dynamic json) {
    if (json == null || json is List) return {};
    if (json is Map) {
      return json.map(
        (k, e) => MapEntry(
          k.toString(),
          (e as List<dynamic>)
              .map((e) => Slot.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
    }
    return {};
  }
}

@JsonSerializable()
class Slot {
  final int? id;
  @JsonKey(name: 'teacher_id')
  final int? teacherId;
  final String? date;
  @JsonKey(name: 'start_time')
  final String? startTime;
  @JsonKey(name: 'end_time')
  final String? endTime;
  @JsonKey(name: 'is_booked')
  final int? isBooked; // API returns 0 or 1 for this endpoint

  Slot({
    this.id,
    this.teacherId,
    this.date,
    this.startTime,
    this.endTime,
    this.isBooked,
  });

  factory Slot.fromJson(Map<String, dynamic> json) => _$SlotFromJson(json);
}

@JsonSerializable()
class AvailabilityPagination {
  final int? total;
  final int? count;
  @JsonKey(name: 'per_page')
  final int? perPage;
  @JsonKey(name: 'current_page')
  final int? currentPage;
  @JsonKey(name: 'total_pages')
  final int? totalPages;

  AvailabilityPagination({
    this.total,
    this.count,
    this.perPage,
    this.currentPage,
    this.totalPages,
  });

  factory AvailabilityPagination.fromJson(Map<String, dynamic> json) =>
      _$AvailabilityPaginationFromJson(json);
}
