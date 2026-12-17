// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'queue_display_snapshot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecentCallItem _$RecentCallItemFromJson(Map<String, dynamic> json) =>
    _RecentCallItem(
      ticketNumber: (json['ticketNumber'] as num).toInt(),
      formattedNumber: json['formattedNumber'] as String,
      counterName: json['counterName'] as String,
      calledAt: DateTime.parse(json['calledAt'] as String),
    );

Map<String, dynamic> _$RecentCallItemToJson(_RecentCallItem instance) =>
    <String, dynamic>{
      'ticketNumber': instance.ticketNumber,
      'formattedNumber': instance.formattedNumber,
      'counterName': instance.counterName,
      'calledAt': instance.calledAt.toIso8601String(),
    };

_QueueDisplaySnapshot _$QueueDisplaySnapshotFromJson(
  Map<String, dynamic> json,
) => _QueueDisplaySnapshot(
  sequenceDate: json['sequenceDate'] as String,
  currentCalledNumber: (json['currentCalledNumber'] as num).toInt(),
  currentFormattedNumber: json['currentFormattedNumber'] as String,
  currentCounterName: json['currentCounterName'] as String,
  lastIssuedNumber: (json['lastIssuedNumber'] as num).toInt(),
  lastIssuedFormattedNumber: json['lastIssuedFormattedNumber'] as String,
  nextIssueNumber: (json['nextIssueNumber'] as num?)?.toInt() ?? 1,
  nextIssueFormattedNumber:
      json['nextIssueFormattedNumber'] as String? ?? '001',
  waitingCount: (json['waitingCount'] as num).toInt(),
  holdCount: (json['holdCount'] as num).toInt(),
  callEventId: json['callEventId'] as String?,
  isRecall: json['isRecall'] as bool? ?? false,
  recentCalls:
      (json['recentCalls'] as List<dynamic>?)
          ?.map((e) => RecentCallItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <RecentCallItem>[],
  nextWaiting:
      (json['nextWaiting'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$QueueDisplaySnapshotToJson(
  _QueueDisplaySnapshot instance,
) => <String, dynamic>{
  'sequenceDate': instance.sequenceDate,
  'currentCalledNumber': instance.currentCalledNumber,
  'currentFormattedNumber': instance.currentFormattedNumber,
  'currentCounterName': instance.currentCounterName,
  'lastIssuedNumber': instance.lastIssuedNumber,
  'lastIssuedFormattedNumber': instance.lastIssuedFormattedNumber,
  'nextIssueNumber': instance.nextIssueNumber,
  'nextIssueFormattedNumber': instance.nextIssueFormattedNumber,
  'waitingCount': instance.waitingCount,
  'holdCount': instance.holdCount,
  'callEventId': instance.callEventId,
  'isRecall': instance.isRecall,
  'recentCalls': instance.recentCalls,
  'nextWaiting': instance.nextWaiting,
  'updatedAt': instance.updatedAt.toIso8601String(),
};
