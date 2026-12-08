// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Notification _$NotificationFromJson(Map<String, dynamic> json) => Notification(
  (json['id'] as num).toInt(),
  (json['useridfrom'] as num).toInt(),
  (json['useridto'] as num).toInt(),
  json['subject'] as String,
  json['smallmessage'] as String,
  json['fullmessage'] as String,
  json['fullmessagehtml'] as String,
  timestampToDateTime((json['timecreated'] as num).toInt()),
);
