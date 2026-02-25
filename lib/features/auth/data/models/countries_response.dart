import 'package:json_annotation/json_annotation.dart';

part 'countries_response.g.dart';

@JsonSerializable()
class CountriesResponse {
  final bool status;
  final String message;
  final CountriesPagination data;

  const CountriesResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory CountriesResponse.fromJson(Map<String, dynamic> json) =>
      _$CountriesResponseFromJson(json);
}

@JsonSerializable()
class CountriesPagination {
  @JsonKey(name: 'current_page')
  final int currentPage;

  @JsonKey(name: 'last_page')
  final int lastPage;

  @JsonKey(name: 'next_page_url')
  final String? nextPageUrl;

  final List<CountryModel> data;

  const CountriesPagination({
    required this.currentPage,
    required this.lastPage,
    this.nextPageUrl,
    required this.data,
  });

  factory CountriesPagination.fromJson(Map<String, dynamic> json) =>
      _$CountriesPaginationFromJson(json);
}

@JsonSerializable()
class CountryModel {
  final int id;
  final String name;
  @JsonKey(name: 'phone_code')
  final String phoneCode;
  final String code;

  const CountryModel({
    required this.id,
    required this.name,
    required this.phoneCode,
    required this.code,
  });

  factory CountryModel.fromJson(Map<String, dynamic> json) =>
      _$CountryModelFromJson(json);
}