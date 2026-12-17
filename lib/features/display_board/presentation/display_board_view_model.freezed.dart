// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'display_board_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DisplayBoardUiState {

 QueueDisplaySnapshot get snapshot; DisplayConnectionStatus get connectionStatus; String? get clientId; String get displayName; String? get connectedDeviceName; String? get connectedDeviceId; String? get counterFilterId; String get storeTitle; String get announcement; bool get isDarkMode; bool get soundEnabled; bool get showCounterName; bool get callHighlightActive; String? get lastError; String? get disconnectAlertMessage; int get disconnectAlertTick;
/// Create a copy of DisplayBoardUiState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DisplayBoardUiStateCopyWith<DisplayBoardUiState> get copyWith => _$DisplayBoardUiStateCopyWithImpl<DisplayBoardUiState>(this as DisplayBoardUiState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DisplayBoardUiState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DisplayBoardUiState&&(identical(other.snapshot, _this.snapshot) || other.snapshot == _this.snapshot)&&(identical(other.connectionStatus, _this.connectionStatus) || other.connectionStatus == _this.connectionStatus)&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.connectedDeviceName, _this.connectedDeviceName) || other.connectedDeviceName == _this.connectedDeviceName)&&(identical(other.connectedDeviceId, _this.connectedDeviceId) || other.connectedDeviceId == _this.connectedDeviceId)&&(identical(other.counterFilterId, _this.counterFilterId) || other.counterFilterId == _this.counterFilterId)&&(identical(other.storeTitle, _this.storeTitle) || other.storeTitle == _this.storeTitle)&&(identical(other.announcement, _this.announcement) || other.announcement == _this.announcement)&&(identical(other.isDarkMode, _this.isDarkMode) || other.isDarkMode == _this.isDarkMode)&&(identical(other.soundEnabled, _this.soundEnabled) || other.soundEnabled == _this.soundEnabled)&&(identical(other.showCounterName, _this.showCounterName) || other.showCounterName == _this.showCounterName)&&(identical(other.callHighlightActive, _this.callHighlightActive) || other.callHighlightActive == _this.callHighlightActive)&&(identical(other.lastError, _this.lastError) || other.lastError == _this.lastError)&&(identical(other.disconnectAlertMessage, _this.disconnectAlertMessage) || other.disconnectAlertMessage == _this.disconnectAlertMessage)&&(identical(other.disconnectAlertTick, _this.disconnectAlertTick) || other.disconnectAlertTick == _this.disconnectAlertTick));
}


@override
int get hashCode {
  final _this = this as DisplayBoardUiState;
  return Object.hash(runtimeType,_this.snapshot,_this.connectionStatus,_this.clientId,_this.displayName,_this.connectedDeviceName,_this.connectedDeviceId,_this.counterFilterId,_this.storeTitle,_this.announcement,_this.isDarkMode,_this.soundEnabled,_this.showCounterName,_this.callHighlightActive,_this.lastError,_this.disconnectAlertMessage,_this.disconnectAlertTick);
}

@override
String toString() {
  final _this = this as DisplayBoardUiState;
  return 'DisplayBoardUiState(snapshot: ${_this.snapshot}, connectionStatus: ${_this.connectionStatus}, clientId: ${_this.clientId}, displayName: ${_this.displayName}, connectedDeviceName: ${_this.connectedDeviceName}, connectedDeviceId: ${_this.connectedDeviceId}, counterFilterId: ${_this.counterFilterId}, storeTitle: ${_this.storeTitle}, announcement: ${_this.announcement}, isDarkMode: ${_this.isDarkMode}, soundEnabled: ${_this.soundEnabled}, showCounterName: ${_this.showCounterName}, callHighlightActive: ${_this.callHighlightActive}, lastError: ${_this.lastError}, disconnectAlertMessage: ${_this.disconnectAlertMessage}, disconnectAlertTick: ${_this.disconnectAlertTick})';
}


}

/// @nodoc
abstract mixin class $DisplayBoardUiStateCopyWith<$Res>  {
  factory $DisplayBoardUiStateCopyWith(DisplayBoardUiState value, $Res Function(DisplayBoardUiState) _then) = _$DisplayBoardUiStateCopyWithImpl;
@useResult
$Res call({
 QueueDisplaySnapshot snapshot, DisplayConnectionStatus connectionStatus, String? clientId, String displayName, String? connectedDeviceName, String? connectedDeviceId, String? counterFilterId, String storeTitle, String announcement, bool isDarkMode, bool soundEnabled, bool showCounterName, bool callHighlightActive, String? lastError, String? disconnectAlertMessage, int disconnectAlertTick
});


$QueueDisplaySnapshotCopyWith<$Res> get snapshot;

}
/// @nodoc
class _$DisplayBoardUiStateCopyWithImpl<$Res>
    implements $DisplayBoardUiStateCopyWith<$Res> {
  _$DisplayBoardUiStateCopyWithImpl(this._self, this._then);

  final DisplayBoardUiState _self;
  final $Res Function(DisplayBoardUiState) _then;

/// Create a copy of DisplayBoardUiState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? snapshot = null,Object? connectionStatus = null,Object? clientId = freezed,Object? displayName = null,Object? connectedDeviceName = freezed,Object? connectedDeviceId = freezed,Object? counterFilterId = freezed,Object? storeTitle = null,Object? announcement = null,Object? isDarkMode = null,Object? soundEnabled = null,Object? showCounterName = null,Object? callHighlightActive = null,Object? lastError = freezed,Object? disconnectAlertMessage = freezed,Object? disconnectAlertTick = null,}) {
  return _then(DisplayBoardUiState(
snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as QueueDisplaySnapshot,connectionStatus: null == connectionStatus ? _self.connectionStatus : connectionStatus // ignore: cast_nullable_to_non_nullable
as DisplayConnectionStatus,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,connectedDeviceName: freezed == connectedDeviceName ? _self.connectedDeviceName : connectedDeviceName // ignore: cast_nullable_to_non_nullable
as String?,connectedDeviceId: freezed == connectedDeviceId ? _self.connectedDeviceId : connectedDeviceId // ignore: cast_nullable_to_non_nullable
as String?,counterFilterId: freezed == counterFilterId ? _self.counterFilterId : counterFilterId // ignore: cast_nullable_to_non_nullable
as String?,storeTitle: null == storeTitle ? _self.storeTitle : storeTitle // ignore: cast_nullable_to_non_nullable
as String,announcement: null == announcement ? _self.announcement : announcement // ignore: cast_nullable_to_non_nullable
as String,isDarkMode: null == isDarkMode ? _self.isDarkMode : isDarkMode // ignore: cast_nullable_to_non_nullable
as bool,soundEnabled: null == soundEnabled ? _self.soundEnabled : soundEnabled // ignore: cast_nullable_to_non_nullable
as bool,showCounterName: null == showCounterName ? _self.showCounterName : showCounterName // ignore: cast_nullable_to_non_nullable
as bool,callHighlightActive: null == callHighlightActive ? _self.callHighlightActive : callHighlightActive // ignore: cast_nullable_to_non_nullable
as bool,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,disconnectAlertMessage: freezed == disconnectAlertMessage ? _self.disconnectAlertMessage : disconnectAlertMessage // ignore: cast_nullable_to_non_nullable
as String?,disconnectAlertTick: null == disconnectAlertTick ? _self.disconnectAlertTick : disconnectAlertTick // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of DisplayBoardUiState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QueueDisplaySnapshotCopyWith<$Res> get snapshot {
  
  return $QueueDisplaySnapshotCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}


/// Adds pattern-matching-related methods to [DisplayBoardUiState].
extension DisplayBoardUiStatePatterns on DisplayBoardUiState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DisplayBoardUiState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DisplayBoardUiState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DisplayBoardUiState value)  $default,){
final _that = this;
switch (_that) {
case _DisplayBoardUiState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DisplayBoardUiState value)?  $default,){
final _that = this;
switch (_that) {
case _DisplayBoardUiState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( QueueDisplaySnapshot snapshot,  DisplayConnectionStatus connectionStatus,  String? clientId,  String displayName,  String? connectedDeviceName,  String? connectedDeviceId,  String? counterFilterId,  String storeTitle,  String announcement,  bool isDarkMode,  bool soundEnabled,  bool showCounterName,  bool callHighlightActive,  String? lastError,  String? disconnectAlertMessage,  int disconnectAlertTick)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DisplayBoardUiState() when $default != null:
return $default(_that.snapshot,_that.connectionStatus,_that.clientId,_that.displayName,_that.connectedDeviceName,_that.connectedDeviceId,_that.counterFilterId,_that.storeTitle,_that.announcement,_that.isDarkMode,_that.soundEnabled,_that.showCounterName,_that.callHighlightActive,_that.lastError,_that.disconnectAlertMessage,_that.disconnectAlertTick);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( QueueDisplaySnapshot snapshot,  DisplayConnectionStatus connectionStatus,  String? clientId,  String displayName,  String? connectedDeviceName,  String? connectedDeviceId,  String? counterFilterId,  String storeTitle,  String announcement,  bool isDarkMode,  bool soundEnabled,  bool showCounterName,  bool callHighlightActive,  String? lastError,  String? disconnectAlertMessage,  int disconnectAlertTick)  $default,) {final _that = this;
switch (_that) {
case _DisplayBoardUiState():
return $default(_that.snapshot,_that.connectionStatus,_that.clientId,_that.displayName,_that.connectedDeviceName,_that.connectedDeviceId,_that.counterFilterId,_that.storeTitle,_that.announcement,_that.isDarkMode,_that.soundEnabled,_that.showCounterName,_that.callHighlightActive,_that.lastError,_that.disconnectAlertMessage,_that.disconnectAlertTick);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( QueueDisplaySnapshot snapshot,  DisplayConnectionStatus connectionStatus,  String? clientId,  String displayName,  String? connectedDeviceName,  String? connectedDeviceId,  String? counterFilterId,  String storeTitle,  String announcement,  bool isDarkMode,  bool soundEnabled,  bool showCounterName,  bool callHighlightActive,  String? lastError,  String? disconnectAlertMessage,  int disconnectAlertTick)?  $default,) {final _that = this;
switch (_that) {
case _DisplayBoardUiState() when $default != null:
return $default(_that.snapshot,_that.connectionStatus,_that.clientId,_that.displayName,_that.connectedDeviceName,_that.connectedDeviceId,_that.counterFilterId,_that.storeTitle,_that.announcement,_that.isDarkMode,_that.soundEnabled,_that.showCounterName,_that.callHighlightActive,_that.lastError,_that.disconnectAlertMessage,_that.disconnectAlertTick);case _:
  return null;

}
}

}

/// @nodoc


class _DisplayBoardUiState extends DisplayBoardUiState {
  const _DisplayBoardUiState({required this.snapshot, this.connectionStatus = DisplayConnectionStatus.idle, this.clientId, this.displayName = '전광판', this.connectedDeviceName, this.connectedDeviceId, this.counterFilterId, this.storeTitle = AppConstants.appName, this.announcement = AppConstants.defaultAnnouncement, this.isDarkMode = false, this.soundEnabled = true, this.showCounterName = true, this.callHighlightActive = false, this.lastError, this.disconnectAlertMessage, this.disconnectAlertTick = 0}): super._();
  

@override final  QueueDisplaySnapshot snapshot;
@override@JsonKey() final  DisplayConnectionStatus connectionStatus;
@override final  String? clientId;
@override@JsonKey() final  String displayName;
@override final  String? connectedDeviceName;
@override final  String? connectedDeviceId;
@override final  String? counterFilterId;
@override@JsonKey() final  String storeTitle;
@override@JsonKey() final  String announcement;
@override@JsonKey() final  bool isDarkMode;
@override@JsonKey() final  bool soundEnabled;
@override@JsonKey() final  bool showCounterName;
@override@JsonKey() final  bool callHighlightActive;
@override final  String? lastError;
@override final  String? disconnectAlertMessage;
@override@JsonKey() final  int disconnectAlertTick;

/// Create a copy of DisplayBoardUiState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DisplayBoardUiStateCopyWith<_DisplayBoardUiState> get copyWith => __$DisplayBoardUiStateCopyWithImpl<_DisplayBoardUiState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DisplayBoardUiState&&(identical(other.snapshot, snapshot) || other.snapshot == snapshot)&&(identical(other.connectionStatus, connectionStatus) || other.connectionStatus == connectionStatus)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.connectedDeviceName, connectedDeviceName) || other.connectedDeviceName == connectedDeviceName)&&(identical(other.connectedDeviceId, connectedDeviceId) || other.connectedDeviceId == connectedDeviceId)&&(identical(other.counterFilterId, counterFilterId) || other.counterFilterId == counterFilterId)&&(identical(other.storeTitle, storeTitle) || other.storeTitle == storeTitle)&&(identical(other.announcement, announcement) || other.announcement == announcement)&&(identical(other.isDarkMode, isDarkMode) || other.isDarkMode == isDarkMode)&&(identical(other.soundEnabled, soundEnabled) || other.soundEnabled == soundEnabled)&&(identical(other.showCounterName, showCounterName) || other.showCounterName == showCounterName)&&(identical(other.callHighlightActive, callHighlightActive) || other.callHighlightActive == callHighlightActive)&&(identical(other.lastError, lastError) || other.lastError == lastError)&&(identical(other.disconnectAlertMessage, disconnectAlertMessage) || other.disconnectAlertMessage == disconnectAlertMessage)&&(identical(other.disconnectAlertTick, disconnectAlertTick) || other.disconnectAlertTick == disconnectAlertTick));
}


@override
int get hashCode {
    return Object.hash(runtimeType,snapshot,connectionStatus,clientId,displayName,connectedDeviceName,connectedDeviceId,counterFilterId,storeTitle,announcement,isDarkMode,soundEnabled,showCounterName,callHighlightActive,lastError,disconnectAlertMessage,disconnectAlertTick);
}

@override
String toString() {
    return 'DisplayBoardUiState(snapshot: $snapshot, connectionStatus: $connectionStatus, clientId: $clientId, displayName: $displayName, connectedDeviceName: $connectedDeviceName, connectedDeviceId: $connectedDeviceId, counterFilterId: $counterFilterId, storeTitle: $storeTitle, announcement: $announcement, isDarkMode: $isDarkMode, soundEnabled: $soundEnabled, showCounterName: $showCounterName, callHighlightActive: $callHighlightActive, lastError: $lastError, disconnectAlertMessage: $disconnectAlertMessage, disconnectAlertTick: $disconnectAlertTick)';
}


}

/// @nodoc
abstract mixin class _$DisplayBoardUiStateCopyWith<$Res> implements $DisplayBoardUiStateCopyWith<$Res> {
  factory _$DisplayBoardUiStateCopyWith(_DisplayBoardUiState value, $Res Function(_DisplayBoardUiState) _then) = __$DisplayBoardUiStateCopyWithImpl;
@override @useResult
$Res call({
 QueueDisplaySnapshot snapshot, DisplayConnectionStatus connectionStatus, String? clientId, String displayName, String? connectedDeviceName, String? connectedDeviceId, String? counterFilterId, String storeTitle, String announcement, bool isDarkMode, bool soundEnabled, bool showCounterName, bool callHighlightActive, String? lastError, String? disconnectAlertMessage, int disconnectAlertTick
});


@override $QueueDisplaySnapshotCopyWith<$Res> get snapshot;

}
/// @nodoc
class __$DisplayBoardUiStateCopyWithImpl<$Res>
    implements _$DisplayBoardUiStateCopyWith<$Res> {
  __$DisplayBoardUiStateCopyWithImpl(this._self, this._then);

  final _DisplayBoardUiState _self;
  final $Res Function(_DisplayBoardUiState) _then;

/// Create a copy of DisplayBoardUiState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? snapshot = null,Object? connectionStatus = null,Object? clientId = freezed,Object? displayName = null,Object? connectedDeviceName = freezed,Object? connectedDeviceId = freezed,Object? counterFilterId = freezed,Object? storeTitle = null,Object? announcement = null,Object? isDarkMode = null,Object? soundEnabled = null,Object? showCounterName = null,Object? callHighlightActive = null,Object? lastError = freezed,Object? disconnectAlertMessage = freezed,Object? disconnectAlertTick = null,}) {
  return _then(_DisplayBoardUiState(
snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as QueueDisplaySnapshot,connectionStatus: null == connectionStatus ? _self.connectionStatus : connectionStatus // ignore: cast_nullable_to_non_nullable
as DisplayConnectionStatus,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,connectedDeviceName: freezed == connectedDeviceName ? _self.connectedDeviceName : connectedDeviceName // ignore: cast_nullable_to_non_nullable
as String?,connectedDeviceId: freezed == connectedDeviceId ? _self.connectedDeviceId : connectedDeviceId // ignore: cast_nullable_to_non_nullable
as String?,counterFilterId: freezed == counterFilterId ? _self.counterFilterId : counterFilterId // ignore: cast_nullable_to_non_nullable
as String?,storeTitle: null == storeTitle ? _self.storeTitle : storeTitle // ignore: cast_nullable_to_non_nullable
as String,announcement: null == announcement ? _self.announcement : announcement // ignore: cast_nullable_to_non_nullable
as String,isDarkMode: null == isDarkMode ? _self.isDarkMode : isDarkMode // ignore: cast_nullable_to_non_nullable
as bool,soundEnabled: null == soundEnabled ? _self.soundEnabled : soundEnabled // ignore: cast_nullable_to_non_nullable
as bool,showCounterName: null == showCounterName ? _self.showCounterName : showCounterName // ignore: cast_nullable_to_non_nullable
as bool,callHighlightActive: null == callHighlightActive ? _self.callHighlightActive : callHighlightActive // ignore: cast_nullable_to_non_nullable
as bool,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,disconnectAlertMessage: freezed == disconnectAlertMessage ? _self.disconnectAlertMessage : disconnectAlertMessage // ignore: cast_nullable_to_non_nullable
as String?,disconnectAlertTick: null == disconnectAlertTick ? _self.disconnectAlertTick : disconnectAlertTick // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of DisplayBoardUiState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QueueDisplaySnapshotCopyWith<$Res> get snapshot {
  
  return $QueueDisplaySnapshotCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}

// dart format on
