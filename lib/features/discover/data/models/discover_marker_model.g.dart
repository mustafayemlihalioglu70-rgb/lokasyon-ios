// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discover_marker_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DiscoverMarkerModelImpl _$$DiscoverMarkerModelImplFromJson(
        Map<String, dynamic> json) =>
    _$DiscoverMarkerModelImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      type: json['type'] as String,
      imageUrl: json['imageUrl'] as String?,
      geohash: json['geohash'] as String,
      createdAt: _dateTimeFromTimestamp(json['createdAt']),
      startAt: _dateTimeFromTimestamp(json['startAt']),
      endAt: _dateTimeFromTimestamp(json['endAt']),
      isSponsored: json['isSponsored'] as bool? ?? false,
    );

Map<String, dynamic> _$$DiscoverMarkerModelImplToJson(
        _$DiscoverMarkerModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'type': instance.type,
      'imageUrl': instance.imageUrl,
      'geohash': instance.geohash,
      'createdAt': _dateTimeToTimestamp(instance.createdAt),
      'startAt': _dateTimeToTimestamp(instance.startAt),
      'endAt': _dateTimeToTimestamp(instance.endAt),
      'isSponsored': instance.isSponsored,
    };
