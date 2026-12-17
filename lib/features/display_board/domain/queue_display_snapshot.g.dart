// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'queue_display_snapshot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecentCallItem _$RecentCallItemFromJson(Map<String, dynamic> json) =>
    _RecentCallItem(
      ticketNumber: (json['ticketNumber'] as num).toInt(),
      formattedNumber: json['formattedNumber'] as String,
      counterId: json['counterId'] as String?,
      counterName: json['counterName'] as String,
      calledAt: DateTime.parse(json['calledAt'] as String),
    );

Map<String, dynamic> _$RecentCallItemToJson(_RecentCallItem instance) =>
    <String, dynamic>{
      'ticketNumber': instance.ticketNumber,
      'formattedNumber': instance.formattedNumber,
      'counterId': instance.counterId,
      'counterName': instance.counterName,
      'calledAt': instance.calledAt.toIso8601String(),
    };

_CounterInfo _$CounterInfoFromJson(Map<String, dynamic> json) =>
    _CounterInfo(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$CounterInfoToJson(_CounterInfo instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

_CounterCallSummary _$CounterCallSummaryFromJson(Map<String, dynamic> json) =>
    _CounterCallSummary(
      counterId: json['counterId'] as String,
      counterName: json['counterName'] as String,
      currentTicketNumber: (json['currentTicketNumber'] as num).toInt(),
      currentFormattedNumber: json['currentFormattedNumber'] as String,
      calledAt: DateTime.parse(json['calledAt'] as String),
    );

Map<String, dynamic> _$CounterCallSummaryToJson(_CounterCallSummary instance) =>
    <String, dynamic>{
      'counterId': instance.counterId,
      'counterName': instance.counterName,
      'currentTicketNumber': instance.currentTicketNumber,
      'currentFormattedNumber': instance.currentFormattedNumber,
      'calledAt': instance.calledAt.toIso8601String(),
    };

_QueueDisplaySnapshot _$QueueDisplaySnapshotFromJson(
  Map<String, dynamic> json,
) => _QueueDisplaySnapshot(
  sequenceDate: json['sequenceDate'] as String,
  currentCalledNumber: (json['currentCalledNumber'] as num).toInt(),
  currentFormattedNumber: json['currentFormattedNumber'] as String,
  currentCounterId: json['currentCounterId'] as String?,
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
  counters:
      (json['counters'] as List<dynamic>?)
          ?.map((e) => CounterInfo.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CounterInfo>[],
  counterCalls:
      (json['counterCalls'] as List<dynamic>?)
          ?.map((e) => CounterCallSummary.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CounterCallSummary>[],
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$QueueDisplaySnapshotToJson(
  _QueueDisplaySnapshot instance,
) => <String, dynamic>{
  'sequenceDate': instance.sequenceDate,
  'currentCalledNumber': instance.currentCalledNumber,
  'currentFormattedNumber': instance.currentFormattedNumber,
  'currentCounterId': instance.currentCounterId,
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
  'counters': instance.counters,
  'counterCalls': instance.counterCalls,
  'updatedAt': instance.updatedAt.toIso8601String(),
};
