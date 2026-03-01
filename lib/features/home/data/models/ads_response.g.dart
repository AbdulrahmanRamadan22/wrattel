// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ads_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdsResponse _$AdsResponseFromJson(Map<String, dynamic> json) => AdsResponse(
  status: json['status'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : AdsData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AdsResponseToJson(AdsResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

AdsData _$AdsDataFromJson(Map<String, dynamic> json) => AdsData(
  currentPage: (json['current_page'] as num?)?.toInt(),
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => AdModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$AdsDataToJson(AdsData instance) => <String, dynamic>{
  'current_page': instance.currentPage,
  'data': instance.data,
};

AdModel _$AdModelFromJson(Map<String, dynamic> json) => AdModel(
  id: (json['id'] as num?)?.toInt(),
  title: json['title'] as String?,
  subtitle: json['subtitle'] as String?,
  bgColor: json['bg_color'] as String?,
  imageUrl: json['image_url'] as String?,
  coupon: json['coupon'] == null
      ? null
      : CouponModel.fromJson(json['coupon'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AdModelToJson(AdModel instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'subtitle': instance.subtitle,
  'bg_color': instance.bgColor,
  'image_url': instance.imageUrl,
  'coupon': instance.coupon,
};

CouponModel _$CouponModelFromJson(Map<String, dynamic> json) => CouponModel(
  id: (json['id'] as num?)?.toInt(),
  code: json['code'] as String?,
  percent: (json['percent'] as num?)?.toInt(),
);

Map<String, dynamic> _$CouponModelToJson(CouponModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'percent': instance.percent,
    };
