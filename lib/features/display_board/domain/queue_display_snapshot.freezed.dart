// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'queue_display_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecentCallItem {

 int get ticketNumber; String get formattedNumber; String get counterName; DateTime get calledAt;
/// Create a copy of RecentCallItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecentCallItemCopyWith<RecentCallItem> get copyWith => _$RecentCallItemCopyWithImpl<RecentCallItem>(this as RecentCallItem, _$identity);

  /// Serializes this RecentCallItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecentCallItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecentCallItem&&(identical(other.ticketNumber, _this.ticketNumber) || other.ticketNumber == _this.ticketNumber)&&(identical(other.formattedNumber, _this.formattedNumber) || other.formattedNumber == _this.formattedNumber)&&(identical(other.counterName, _this.counterName) || other.counterName == _this.counterName)&&(identical(other.calledAt, _this.calledAt) || other.calledAt == _this.calledAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecentCallItem;
  return Object.hash(runtimeType,_this.ticketNumber,_this.formattedNumber,_this.counterName,_this.calledAt);
}

@override
String toString() {
  final _this = this as RecentCallItem;
  return 'RecentCallItem(ticketNumber: ${_this.ticketNumber}, formattedNumber: ${_this.formattedNumber}, counterName: ${_this.counterName}, calledAt: ${_this.calledAt})';
}


}

/// @nodoc
abstract mixin class $RecentCallItemCopyWith<$Res>  {
  factory $RecentCallItemCopyWith(RecentCallItem value, $Res Function(RecentCallItem) _then) = _$RecentCallItemCopyWithImpl;
@useResult
$Res call({
 int ticketNumber, String formattedNumber, String counterName, DateTime calledAt
});




}
/// @nodoc
class _$RecentCallItemCopyWithImpl<$Res>
    implements $RecentCallItemCopyWith<$Res> {
  _$RecentCallItemCopyWithImpl(this._self, this._then);

  final RecentCallItem _self;
  final $Res Function(RecentCallItem) _then;

/// Create a copy of RecentCallItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ticketNumber = null,Object? formattedNumber = null,Object? counterName = null,Object? calledAt = null,}) {
  return _then(RecentCallItem(
ticketNumber: null == ticketNumber ? _self.ticketNumber : ticketNumber // ignore: cast_nullable_to_non_nullable
as int,formattedNumber: null == formattedNumber ? _self.formattedNumber : formattedNumber // ignore: cast_nullable_to_non_nullable
as String,counterName: null == counterName ? _self.counterName : counterName // ignore: cast_nullable_to_non_nullable
as String,calledAt: null == calledAt ? _self.calledAt : calledAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [RecentCallItem].
extension RecentCallItemPatterns on RecentCallItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecentCallItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecentCallItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecentCallItem value)  $default,){
final _that = this;
switch (_that) {
case _RecentCallItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecentCallItem value)?  $default,){
final _that = this;
switch (_that) {
case _RecentCallItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int ticketNumber,  String formattedNumber,  String counterName,  DateTime calledAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecentCallItem() when $default != null:
return $default(_that.ticketNumber,_that.formattedNumber,_that.counterName,_that.calledAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int ticketNumber,  String formattedNumber,  String counterName,  DateTime calledAt)  $default,) {final _that = this;
switch (_that) {
case _RecentCallItem():
return $default(_that.ticketNumber,_that.formattedNumber,_that.counterName,_that.calledAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int ticketNumber,  String formattedNumber,  String counterName,  DateTime calledAt)?  $default,) {final _that = this;
switch (_that) {
case _RecentCallItem() when $default != null:
return $default(_that.ticketNumber,_that.formattedNumber,_that.counterName,_that.calledAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecentCallItem implements RecentCallItem {
  const _RecentCallItem({required this.ticketNumber, required this.formattedNumber, required this.counterName, required this.calledAt});
  factory _RecentCallItem.fromJson(Map<String, dynamic> json) => _$RecentCallItemFromJson(json);

@override final  int ticketNumber;
@override final  String formattedNumber;
@override final  String counterName;
@override final  DateTime calledAt;

/// Create a copy of RecentCallItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecentCallItemCopyWith<_RecentCallItem> get copyWith => __$RecentCallItemCopyWithImpl<_RecentCallItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecentCallItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecentCallItem&&(identical(other.ticketNumber, ticketNumber) || other.ticketNumber == ticketNumber)&&(identical(other.formattedNumber, formattedNumber) || other.formattedNumber == formattedNumber)&&(identical(other.counterName, counterName) || other.counterName == counterName)&&(identical(other.calledAt, calledAt) || other.calledAt == calledAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ticketNumber,formattedNumber,counterName,calledAt);
}

@override
String toString() {
    return 'RecentCallItem(ticketNumber: $ticketNumber, formattedNumber: $formattedNumber, counterName: $counterName, calledAt: $calledAt)';
}


}

/// @nodoc
abstract mixin class _$RecentCallItemCopyWith<$Res> implements $RecentCallItemCopyWith<$Res> {
  factory _$RecentCallItemCopyWith(_RecentCallItem value, $Res Function(_RecentCallItem) _then) = __$RecentCallItemCopyWithImpl;
@override @useResult
$Res call({
 int ticketNumber, String formattedNumber, String counterName, DateTime calledAt
});




}
/// @nodoc
class __$RecentCallItemCopyWithImpl<$Res>
    implements _$RecentCallItemCopyWith<$Res> {
  __$RecentCallItemCopyWithImpl(this._self, this._then);

  final _RecentCallItem _self;
  final $Res Function(_RecentCallItem) _then;

/// Create a copy of RecentCallItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ticketNumber = null,Object? formattedNumber = null,Object? counterName = null,Object? calledAt = null,}) {
  return _then(_RecentCallItem(
ticketNumber: null == ticketNumber ? _self.ticketNumber : ticketNumber // ignore: cast_nullable_to_non_nullable
as int,formattedNumber: null == formattedNumber ? _self.formattedNumber : formattedNumber // ignore: cast_nullable_to_non_nullable
as String,counterName: null == counterName ? _self.counterName : counterName // ignore: cast_nullable_to_non_nullable
as String,calledAt: null == calledAt ? _self.calledAt : calledAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$QueueDisplaySnapshot {

 String get sequenceDate; int get currentCalledNumber; String get currentFormattedNumber; String get currentCounterName; int get lastIssuedNumber; String get lastIssuedFormattedNumber; int get nextIssueNumber; String get nextIssueFormattedNumber; int get waitingCount; int get holdCount; String? get callEventId; bool get isRecall; List<RecentCallItem> get recentCalls; List<String> get nextWaiting; DateTime get updatedAt;
/// Create a copy of QueueDisplaySnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QueueDisplaySnapshotCopyWith<QueueDisplaySnapshot> get copyWith => _$QueueDisplaySnapshotCopyWithImpl<QueueDisplaySnapshot>(this as QueueDisplaySnapshot, _$identity);

  /// Serializes this QueueDisplaySnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QueueDisplaySnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QueueDisplaySnapshot&&(identical(other.sequenceDate, _this.sequenceDate) || other.sequenceDate == _this.sequenceDate)&&(identical(other.currentCalledNumber, _this.currentCalledNumber) || other.currentCalledNumber == _this.currentCalledNumber)&&(identical(other.currentFormattedNumber, _this.currentFormattedNumber) || other.currentFormattedNumber == _this.currentFormattedNumber)&&(identical(other.currentCounterName, _this.currentCounterName) || other.currentCounterName == _this.currentCounterName)&&(identical(other.lastIssuedNumber, _this.lastIssuedNumber) || other.lastIssuedNumber == _this.lastIssuedNumber)&&(identical(other.lastIssuedFormattedNumber, _this.lastIssuedFormattedNumber) || other.lastIssuedFormattedNumber == _this.lastIssuedFormattedNumber)&&(identical(other.nextIssueNumber, _this.nextIssueNumber) || other.nextIssueNumber == _this.nextIssueNumber)&&(identical(other.nextIssueFormattedNumber, _this.nextIssueFormattedNumber) || other.nextIssueFormattedNumber == _this.nextIssueFormattedNumber)&&(identical(other.waitingCount, _this.waitingCount) || other.waitingCount == _this.waitingCount)&&(identical(other.holdCount, _this.holdCount) || other.holdCount == _this.holdCount)&&(identical(other.callEventId, _this.callEventId) || other.callEventId == _this.callEventId)&&(identical(other.isRecall, _this.isRecall) || other.isRecall == _this.isRecall)&&const DeepCollectionEquality().equals(other.recentCalls, _this.recentCalls)&&const DeepCollectionEquality().equals(other.nextWaiting, _this.nextWaiting)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QueueDisplaySnapshot;
  return Object.hash(runtimeType,_this.sequenceDate,_this.currentCalledNumber,_this.currentFormattedNumber,_this.currentCounterName,_this.lastIssuedNumber,_this.lastIssuedFormattedNumber,_this.nextIssueNumber,_this.nextIssueFormattedNumber,_this.waitingCount,_this.holdCount,_this.callEventId,_this.isRecall,const DeepCollectionEquality().hash(_this.recentCalls),const DeepCollectionEquality().hash(_this.nextWaiting),_this.updatedAt);
}

@override
String toString() {
  final _this = this as QueueDisplaySnapshot;
  return 'QueueDisplaySnapshot(sequenceDate: ${_this.sequenceDate}, currentCalledNumber: ${_this.currentCalledNumber}, currentFormattedNumber: ${_this.currentFormattedNumber}, currentCounterName: ${_this.currentCounterName}, lastIssuedNumber: ${_this.lastIssuedNumber}, lastIssuedFormattedNumber: ${_this.lastIssuedFormattedNumber}, nextIssueNumber: ${_this.nextIssueNumber}, nextIssueFormattedNumber: ${_this.nextIssueFormattedNumber}, waitingCount: ${_this.waitingCount}, holdCount: ${_this.holdCount}, callEventId: ${_this.callEventId}, isRecall: ${_this.isRecall}, recentCalls: ${_this.recentCalls}, nextWaiting: ${_this.nextWaiting}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $QueueDisplaySnapshotCopyWith<$Res>  {
  factory $QueueDisplaySnapshotCopyWith(QueueDisplaySnapshot value, $Res Function(QueueDisplaySnapshot) _then) = _$QueueDisplaySnapshotCopyWithImpl;
@useResult
$Res call({
 String sequenceDate, int currentCalledNumber, String currentFormattedNumber, String currentCounterName, int lastIssuedNumber, String lastIssuedFormattedNumber, int nextIssueNumber, String nextIssueFormattedNumber, int waitingCount, int holdCount, String? callEventId, bool isRecall, List<RecentCallItem> recentCalls, List<String> nextWaiting, DateTime updatedAt
});




}
/// @nodoc
class _$QueueDisplaySnapshotCopyWithImpl<$Res>
    implements $QueueDisplaySnapshotCopyWith<$Res> {
  _$QueueDisplaySnapshotCopyWithImpl(this._self, this._then);

  final QueueDisplaySnapshot _self;
  final $Res Function(QueueDisplaySnapshot) _then;

/// Create a copy of QueueDisplaySnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sequenceDate = null,Object? currentCalledNumber = null,Object? currentFormattedNumber = null,Object? currentCounterName = null,Object? lastIssuedNumber = null,Object? lastIssuedFormattedNumber = null,Object? nextIssueNumber = null,Object? nextIssueFormattedNumber = null,Object? waitingCount = null,Object? holdCount = null,Object? callEventId = freezed,Object? isRecall = null,Object? recentCalls = null,Object? nextWaiting = null,Object? updatedAt = null,}) {
  return _then(QueueDisplaySnapshot(
sequenceDate: null == sequenceDate ? _self.sequenceDate : sequenceDate // ignore: cast_nullable_to_non_nullable
as String,currentCalledNumber: null == currentCalledNumber ? _self.currentCalledNumber : currentCalledNumber // ignore: cast_nullable_to_non_nullable
as int,currentFormattedNumber: null == currentFormattedNumber ? _self.currentFormattedNumber : currentFormattedNumber // ignore: cast_nullable_to_non_nullable
as String,currentCounterName: null == currentCounterName ? _self.currentCounterName : currentCounterName // ignore: cast_nullable_to_non_nullable
as String,lastIssuedNumber: null == lastIssuedNumber ? _self.lastIssuedNumber : lastIssuedNumber // ignore: cast_nullable_to_non_nullable
as int,lastIssuedFormattedNumber: null == lastIssuedFormattedNumber ? _self.lastIssuedFormattedNumber : lastIssuedFormattedNumber // ignore: cast_nullable_to_non_nullable
as String,nextIssueNumber: null == nextIssueNumber ? _self.nextIssueNumber : nextIssueNumber // ignore: cast_nullable_to_non_nullable
as int,nextIssueFormattedNumber: null == nextIssueFormattedNumber ? _self.nextIssueFormattedNumber : nextIssueFormattedNumber // ignore: cast_nullable_to_non_nullable
as String,waitingCount: null == waitingCount ? _self.waitingCount : waitingCount // ignore: cast_nullable_to_non_nullable
as int,holdCount: null == holdCount ? _self.holdCount : holdCount // ignore: cast_nullable_to_non_nullable
as int,callEventId: freezed == callEventId ? _self.callEventId : callEventId // ignore: cast_nullable_to_non_nullable
as String?,isRecall: null == isRecall ? _self.isRecall : isRecall // ignore: cast_nullable_to_non_nullable
as bool,recentCalls: null == recentCalls ? _self.recentCalls : recentCalls // ignore: cast_nullable_to_non_nullable
as List<RecentCallItem>,nextWaiting: null == nextWaiting ? _self.nextWaiting : nextWaiting // ignore: cast_nullable_to_non_nullable
as List<String>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [QueueDisplaySnapshot].
extension QueueDisplaySnapshotPatterns on QueueDisplaySnapshot {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QueueDisplaySnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QueueDisplaySnapshot() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QueueDisplaySnapshot value)  $default,){
final _that = this;
switch (_that) {
case _QueueDisplaySnapshot():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QueueDisplaySnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _QueueDisplaySnapshot() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sequenceDate,  int currentCalledNumber,  String currentFormattedNumber,  String currentCounterName,  int lastIssuedNumber,  String lastIssuedFormattedNumber,  int nextIssueNumber,  String nextIssueFormattedNumber,  int waitingCount,  int holdCount,  String? callEventId,  bool isRecall,  List<RecentCallItem> recentCalls,  List<String> nextWaiting,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QueueDisplaySnapshot() when $default != null:
return $default(_that.sequenceDate,_that.currentCalledNumber,_that.currentFormattedNumber,_that.currentCounterName,_that.lastIssuedNumber,_that.lastIssuedFormattedNumber,_that.nextIssueNumber,_that.nextIssueFormattedNumber,_that.waitingCount,_that.holdCount,_that.callEventId,_that.isRecall,_that.recentCalls,_that.nextWaiting,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sequenceDate,  int currentCalledNumber,  String currentFormattedNumber,  String currentCounterName,  int lastIssuedNumber,  String lastIssuedFormattedNumber,  int nextIssueNumber,  String nextIssueFormattedNumber,  int waitingCount,  int holdCount,  String? callEventId,  bool isRecall,  List<RecentCallItem> recentCalls,  List<String> nextWaiting,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _QueueDisplaySnapshot():
return $default(_that.sequenceDate,_that.currentCalledNumber,_that.currentFormattedNumber,_that.currentCounterName,_that.lastIssuedNumber,_that.lastIssuedFormattedNumber,_that.nextIssueNumber,_that.nextIssueFormattedNumber,_that.waitingCount,_that.holdCount,_that.callEventId,_that.isRecall,_that.recentCalls,_that.nextWaiting,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sequenceDate,  int currentCalledNumber,  String currentFormattedNumber,  String currentCounterName,  int lastIssuedNumber,  String lastIssuedFormattedNumber,  int nextIssueNumber,  String nextIssueFormattedNumber,  int waitingCount,  int holdCount,  String? callEventId,  bool isRecall,  List<RecentCallItem> recentCalls,  List<String> nextWaiting,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _QueueDisplaySnapshot() when $default != null:
return $default(_that.sequenceDate,_that.currentCalledNumber,_that.currentFormattedNumber,_that.currentCounterName,_that.lastIssuedNumber,_that.lastIssuedFormattedNumber,_that.nextIssueNumber,_that.nextIssueFormattedNumber,_that.waitingCount,_that.holdCount,_that.callEventId,_that.isRecall,_that.recentCalls,_that.nextWaiting,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QueueDisplaySnapshot implements QueueDisplaySnapshot {
  const _QueueDisplaySnapshot({required this.sequenceDate, required this.currentCalledNumber, required this.currentFormattedNumber, required this.currentCounterName, required this.lastIssuedNumber, required this.lastIssuedFormattedNumber, this.nextIssueNumber = 1, this.nextIssueFormattedNumber = '001', required this.waitingCount, required this.holdCount, this.callEventId, this.isRecall = false,  List<RecentCallItem> recentCalls = const <RecentCallItem>[],  List<String> nextWaiting = const <String>[], required this.updatedAt}): _recentCalls = recentCalls,_nextWaiting = nextWaiting;
  factory _QueueDisplaySnapshot.fromJson(Map<String, dynamic> json) => _$QueueDisplaySnapshotFromJson(json);

@override final  String sequenceDate;
@override final  int currentCalledNumber;
@override final  String currentFormattedNumber;
@override final  String currentCounterName;
@override final  int lastIssuedNumber;
@override final  String lastIssuedFormattedNumber;
@override@JsonKey() final  int nextIssueNumber;
@override@JsonKey() final  String nextIssueFormattedNumber;
@override final  int waitingCount;
@override final  int holdCount;
@override final  String? callEventId;
@override@JsonKey() final  bool isRecall;
 final  List<RecentCallItem> _recentCalls;
@override@JsonKey() List<RecentCallItem> get recentCalls {
  if (_recentCalls is EqualUnmodifiableListView) return _recentCalls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentCalls);
}

 final  List<String> _nextWaiting;
@override@JsonKey() List<String> get nextWaiting {
  if (_nextWaiting is EqualUnmodifiableListView) return _nextWaiting;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nextWaiting);
}

@override final  DateTime updatedAt;

/// Create a copy of QueueDisplaySnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QueueDisplaySnapshotCopyWith<_QueueDisplaySnapshot> get copyWith => __$QueueDisplaySnapshotCopyWithImpl<_QueueDisplaySnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QueueDisplaySnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QueueDisplaySnapshot&&(identical(other.sequenceDate, sequenceDate) || other.sequenceDate == sequenceDate)&&(identical(other.currentCalledNumber, currentCalledNumber) || other.currentCalledNumber == currentCalledNumber)&&(identical(other.currentFormattedNumber, currentFormattedNumber) || other.currentFormattedNumber == currentFormattedNumber)&&(identical(other.currentCounterName, currentCounterName) || other.currentCounterName == currentCounterName)&&(identical(other.lastIssuedNumber, lastIssuedNumber) || other.lastIssuedNumber == lastIssuedNumber)&&(identical(other.lastIssuedFormattedNumber, lastIssuedFormattedNumber) || other.lastIssuedFormattedNumber == lastIssuedFormattedNumber)&&(identical(other.nextIssueNumber, nextIssueNumber) || other.nextIssueNumber == nextIssueNumber)&&(identical(other.nextIssueFormattedNumber, nextIssueFormattedNumber) || other.nextIssueFormattedNumber == nextIssueFormattedNumber)&&(identical(other.waitingCount, waitingCount) || other.waitingCount == waitingCount)&&(identical(other.holdCount, holdCount) || other.holdCount == holdCount)&&(identical(other.callEventId, callEventId) || other.callEventId == callEventId)&&(identical(other.isRecall, isRecall) || other.isRecall == isRecall)&&const DeepCollectionEquality().equals(other.recentCalls, _recentCalls)&&const DeepCollectionEquality().equals(other.nextWaiting, _nextWaiting)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sequenceDate,currentCalledNumber,currentFormattedNumber,currentCounterName,lastIssuedNumber,lastIssuedFormattedNumber,nextIssueNumber,nextIssueFormattedNumber,waitingCount,holdCount,callEventId,isRecall,const DeepCollectionEquality().hash(_recentCalls),const DeepCollectionEquality().hash(_nextWaiting),updatedAt);
}

@override
String toString() {
    return 'QueueDisplaySnapshot(sequenceDate: $sequenceDate, currentCalledNumber: $currentCalledNumber, currentFormattedNumber: $currentFormattedNumber, currentCounterName: $currentCounterName, lastIssuedNumber: $lastIssuedNumber, lastIssuedFormattedNumber: $lastIssuedFormattedNumber, nextIssueNumber: $nextIssueNumber, nextIssueFormattedNumber: $nextIssueFormattedNumber, waitingCount: $waitingCount, holdCount: $holdCount, callEventId: $callEventId, isRecall: $isRecall, recentCalls: $recentCalls, nextWaiting: $nextWaiting, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$QueueDisplaySnapshotCopyWith<$Res> implements $QueueDisplaySnapshotCopyWith<$Res> {
  factory _$QueueDisplaySnapshotCopyWith(_QueueDisplaySnapshot value, $Res Function(_QueueDisplaySnapshot) _then) = __$QueueDisplaySnapshotCopyWithImpl;
@override @useResult
$Res call({
 String sequenceDate, int currentCalledNumber, String currentFormattedNumber, String currentCounterName, int lastIssuedNumber, String lastIssuedFormattedNumber, int nextIssueNumber, String nextIssueFormattedNumber, int waitingCount, int holdCount, String? callEventId, bool isRecall, List<RecentCallItem> recentCalls, List<String> nextWaiting, DateTime updatedAt
});




}
/// @nodoc
class __$QueueDisplaySnapshotCopyWithImpl<$Res>
    implements _$QueueDisplaySnapshotCopyWith<$Res> {
  __$QueueDisplaySnapshotCopyWithImpl(this._self, this._then);

  final _QueueDisplaySnapshot _self;
  final $Res Function(_QueueDisplaySnapshot) _then;

/// Create a copy of QueueDisplaySnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sequenceDate = null,Object? currentCalledNumber = null,Object? currentFormattedNumber = null,Object? currentCounterName = null,Object? lastIssuedNumber = null,Object? lastIssuedFormattedNumber = null,Object? nextIssueNumber = null,Object? nextIssueFormattedNumber = null,Object? waitingCount = null,Object? holdCount = null,Object? callEventId = freezed,Object? isRecall = null,Object? recentCalls = null,Object? nextWaiting = null,Object? updatedAt = null,}) {
  return _then(_QueueDisplaySnapshot(
sequenceDate: null == sequenceDate ? _self.sequenceDate : sequenceDate // ignore: cast_nullable_to_non_nullable
as String,currentCalledNumber: null == currentCalledNumber ? _self.currentCalledNumber : currentCalledNumber // ignore: cast_nullable_to_non_nullable
as int,currentFormattedNumber: null == currentFormattedNumber ? _self.currentFormattedNumber : currentFormattedNumber // ignore: cast_nullable_to_non_nullable
as String,currentCounterName: null == currentCounterName ? _self.currentCounterName : currentCounterName // ignore: cast_nullable_to_non_nullable
as String,lastIssuedNumber: null == lastIssuedNumber ? _self.lastIssuedNumber : lastIssuedNumber // ignore: cast_nullable_to_non_nullable
as int,lastIssuedFormattedNumber: null == lastIssuedFormattedNumber ? _self.lastIssuedFormattedNumber : lastIssuedFormattedNumber // ignore: cast_nullable_to_non_nullable
as String,nextIssueNumber: null == nextIssueNumber ? _self.nextIssueNumber : nextIssueNumber // ignore: cast_nullable_to_non_nullable
as int,nextIssueFormattedNumber: null == nextIssueFormattedNumber ? _self.nextIssueFormattedNumber : nextIssueFormattedNumber // ignore: cast_nullable_to_non_nullable
as String,waitingCount: null == waitingCount ? _self.waitingCount : waitingCount // ignore: cast_nullable_to_non_nullable
as int,holdCount: null == holdCount ? _self.holdCount : holdCount // ignore: cast_nullable_to_non_nullable
as int,callEventId: freezed == callEventId ? _self.callEventId : callEventId // ignore: cast_nullable_to_non_nullable
as String?,isRecall: null == isRecall ? _self.isRecall : isRecall // ignore: cast_nullable_to_non_nullable
as bool,recentCalls: null == recentCalls ? _self._recentCalls : recentCalls // ignore: cast_nullable_to_non_nullable
as List<RecentCallItem>,nextWaiting: null == nextWaiting ? _self._nextWaiting : nextWaiting // ignore: cast_nullable_to_non_nullable
as List<String>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
