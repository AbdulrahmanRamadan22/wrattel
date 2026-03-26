// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'countries_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CountriesResponse _$CountriesResponseFromJson(Map<String, dynamic> json) =>
    CountriesResponse(
      status: json['status'] as bool,
      message: json['message'] as String,
      data: CountriesPagination.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CountriesResponseToJson(CountriesResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

CountriesPagination _$CountriesPaginationFromJson(Map<String, dynamic> json) =>
    CountriesPagination(
      currentPage: (json['current_page'] as num).toInt(),
      lastPage: (json['last_page'] as num).toInt(),
      nextPageUrl: json['next_page_url'] as String?,
      data: (json['data'] as List<dynamic>)
          .map((e) => CountryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CountriesPaginationToJson(
  CountriesPagination instance,
) => <String, dynamic>{
  'current_page': instance.currentPage,
  'last_page': instance.lastPage,
  'next_page_url': instance.nextPageUrl,
  'data': instance.data,
};

CountryModel _$CountryModelFromJson(Map<String, dynamic> json) => CountryModel(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  phoneCode: json['phone_code'] as String,
  code: json['code'] as String,
);

Map<String, dynamic> _$CountryModelToJson(CountryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone_code': instance.phoneCode,
      'code': instance.code,
    };
