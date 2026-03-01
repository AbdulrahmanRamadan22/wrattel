// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracks_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TracksResponse _$TracksResponseFromJson(Map<String, dynamic> json) =>
    TracksResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : TracksData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$TracksResponseToJson(TracksResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

TracksData _$TracksDataFromJson(Map<String, dynamic> json) => TracksData(
  currentPage: (json['current_page'] as num?)?.toInt(),
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => TrackModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$TracksDataToJson(TracksData instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'data': instance.data,
    };

TrackModel _$TrackModelFromJson(Map<String, dynamic> json) => TrackModel(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String?,
  targetGroup: json['target_group'] as String?,
  marketingValue: json['marketing_value'] as String?,
  description: json['description'] as String?,
  iconUrl: json['icon_url'] as String?,
  createdAt: json['created_at'] as String?,
);

Map<String, dynamic> _$TrackModelToJson(TrackModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'target_group': instance.targetGroup,
      'marketing_value': instance.marketingValue,
      'description': instance.description,
      'icon_url': instance.iconUrl,
      'created_at': instance.createdAt,
    };
