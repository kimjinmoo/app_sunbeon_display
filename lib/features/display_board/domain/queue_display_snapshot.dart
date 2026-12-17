import 'package:freezed_annotation/freezed_annotation.dart';

part 'queue_display_snapshot.freezed.dart';
part 'queue_display_snapshot.g.dart';

@freezed
abstract class RecentCallItem with _$RecentCallItem {
  const factory RecentCallItem({
    required int ticketNumber,
    required String formattedNumber,
    String? counterId,
    required String counterName,
    required DateTime calledAt,
  }) = _RecentCallItem;

  factory RecentCallItem.fromJson(Map<String, dynamic> json) =>
      _$RecentCallItemFromJson(json);
}

@freezed
abstract class CounterInfo with _$CounterInfo {
  const factory CounterInfo({required String id, required String name}) =
      _CounterInfo;

  factory CounterInfo.fromJson(Map<String, dynamic> json) =>
      _$CounterInfoFromJson(json);
}

@freezed
abstract class CounterCallSummary with _$CounterCallSummary {
  const factory CounterCallSummary({
    required String counterId,
    required String counterName,
    required int currentTicketNumber,
    required String currentFormattedNumber,
    required DateTime calledAt,
  }) = _CounterCallSummary;

  factory CounterCallSummary.fromJson(Map<String, dynamic> json) =>
      _$CounterCallSummaryFromJson(json);
}

@freezed
abstract class QueueDisplaySnapshot with _$QueueDisplaySnapshot {
  const QueueDisplaySnapshot._();

  const factory QueueDisplaySnapshot({
    required String sequenceDate,
    required int currentCalledNumber,
    required String currentFormattedNumber,
    String? currentCounterId,
    required String currentCounterName,
    required int lastIssuedNumber,
    required String lastIssuedFormattedNumber,
    @Default(1) int nextIssueNumber,
    @Default('001') String nextIssueFormattedNumber,
    required int waitingCount,
    required int holdCount,
    String? callEventId,
    @Default(false) bool isRecall,
    @Default(<RecentCallItem>[]) List<RecentCallItem> recentCalls,
    @Default(<String>[]) List<String> nextWaiting,
    @Default(<CounterInfo>[]) List<CounterInfo> counters,
    @Default(<CounterCallSummary>[]) List<CounterCallSummary> counterCalls,
    required DateTime updatedAt,
  }) = _QueueDisplaySnapshot;

  factory QueueDisplaySnapshot.fromJson(Map<String, dynamic> json) =>
      _$QueueDisplaySnapshotFromJson(json);

  factory QueueDisplaySnapshot.empty() => QueueDisplaySnapshot(
    sequenceDate: '',
    currentCalledNumber: 0,
    currentFormattedNumber: '000',
    currentCounterName: '',
    lastIssuedNumber: 0,
    lastIssuedFormattedNumber: '000',
    nextIssueNumber: 1,
    nextIssueFormattedNumber: '001',
    waitingCount: 0,
    holdCount: 0,
    updatedAt: DateTime.now().toUtc(),
  );

  /// Projects a 1:N shared broadcast snapshot for a specific [counterFilterId].
  /// Returns `this` unchanged when [counterFilterId] is null/empty.
  QueueDisplaySnapshot projectForCounter(String? counterFilterId) {
    if (counterFilterId == null || counterFilterId.isEmpty) {
      return this;
    }

    final matchingCounter = counterCalls
        .where((c) => c.counterId == counterFilterId)
        .firstOrNull;
    final matchingRecent = recentCalls
        .where((r) => r.counterId == counterFilterId)
        .toList();
    final counterLabel = counters
        .where((c) => c.id == counterFilterId)
        .firstOrNull
        ?.name;

    final isTargetCallEvent = currentCounterId == counterFilterId;

    return copyWith(
      currentCalledNumber:
          matchingCounter?.currentTicketNumber ??
          (isTargetCallEvent ? currentCalledNumber : 0),
      currentFormattedNumber:
          matchingCounter?.currentFormattedNumber ??
          (isTargetCallEvent ? currentFormattedNumber : '000'),
      currentCounterId: counterFilterId,
      currentCounterName:
          matchingCounter?.counterName ?? counterLabel ?? currentCounterName,
      recentCalls: matchingRecent,
      isRecall: isTargetCallEvent ? isRecall : false,
    );
  }
}
