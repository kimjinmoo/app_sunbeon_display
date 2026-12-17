import 'package:freezed_annotation/freezed_annotation.dart';

part 'queue_display_snapshot.freezed.dart';
part 'queue_display_snapshot.g.dart';

@freezed
abstract class RecentCallItem with _$RecentCallItem {
  const factory RecentCallItem({
    required int ticketNumber,
    required String formattedNumber,
    required String counterName,
    required DateTime calledAt,
  }) = _RecentCallItem;

  factory RecentCallItem.fromJson(Map<String, dynamic> json) =>
      _$RecentCallItemFromJson(json);
}

@freezed
abstract class QueueDisplaySnapshot with _$QueueDisplaySnapshot {
  const factory QueueDisplaySnapshot({
    required String sequenceDate,
    required int currentCalledNumber,
    required String currentFormattedNumber,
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
}
