// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_state_machine.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallStateData {
  CallState get state;
  String? get callId;
  String? get contactId;
  String? get contactName;
  CallType? get callType;
  bool get isGroupCall;
  List<String> get participants;
  DateTime? get startTime;
  int get duration;
  String? get error;
  CallDirection get direction; // Caller profile data fields
  ProfileImageModel? get callerPhoto;
  String? get callerDisplayName;
  Map<String, dynamic>? get callerMetadata;

  /// Create a copy of CallStateData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallStateDataCopyWith<CallStateData> get copyWith =>
      _$CallStateDataCopyWithImpl<CallStateData>(
          this as CallStateData, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallStateData &&
            (identical(other.state, state) || other.state == state) &&
            (identical(other.callId, callId) || other.callId == callId) &&
            (identical(other.contactId, contactId) ||
                other.contactId == contactId) &&
            (identical(other.contactName, contactName) ||
                other.contactName == contactName) &&
            (identical(other.callType, callType) ||
                other.callType == callType) &&
            (identical(other.isGroupCall, isGroupCall) ||
                other.isGroupCall == isGroupCall) &&
            const DeepCollectionEquality()
                .equals(other.participants, participants) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.direction, direction) ||
                other.direction == direction) &&
            (identical(other.callerPhoto, callerPhoto) ||
                other.callerPhoto == callerPhoto) &&
            (identical(other.callerDisplayName, callerDisplayName) ||
                other.callerDisplayName == callerDisplayName) &&
            const DeepCollectionEquality()
                .equals(other.callerMetadata, callerMetadata));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      state,
      callId,
      contactId,
      contactName,
      callType,
      isGroupCall,
      const DeepCollectionEquality().hash(participants),
      startTime,
      duration,
      error,
      direction,
      callerPhoto,
      callerDisplayName,
      const DeepCollectionEquality().hash(callerMetadata));

  @override
  String toString() {
    return 'CallStateData(state: $state, callId: $callId, contactId: $contactId, contactName: $contactName, callType: $callType, isGroupCall: $isGroupCall, participants: $participants, startTime: $startTime, duration: $duration, error: $error, direction: $direction, callerPhoto: $callerPhoto, callerDisplayName: $callerDisplayName, callerMetadata: $callerMetadata)';
  }
}

/// @nodoc
abstract mixin class $CallStateDataCopyWith<$Res> {
  factory $CallStateDataCopyWith(
          CallStateData value, $Res Function(CallStateData) _then) =
      _$CallStateDataCopyWithImpl;
  @useResult
  $Res call(
      {CallState state,
      String? callId,
      String? contactId,
      String? contactName,
      CallType? callType,
      bool isGroupCall,
      List<String> participants,
      DateTime? startTime,
      int duration,
      String? error,
      CallDirection direction,
      ProfileImageModel? callerPhoto,
      String? callerDisplayName,
      Map<String, dynamic>? callerMetadata});
}

/// @nodoc
class _$CallStateDataCopyWithImpl<$Res>
    implements $CallStateDataCopyWith<$Res> {
  _$CallStateDataCopyWithImpl(this._self, this._then);

  final CallStateData _self;
  final $Res Function(CallStateData) _then;

  /// Create a copy of CallStateData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? state = null,
    Object? callId = freezed,
    Object? contactId = freezed,
    Object? contactName = freezed,
    Object? callType = freezed,
    Object? isGroupCall = null,
    Object? participants = null,
    Object? startTime = freezed,
    Object? duration = null,
    Object? error = freezed,
    Object? direction = null,
    Object? callerPhoto = freezed,
    Object? callerDisplayName = freezed,
    Object? callerMetadata = freezed,
  }) {
    return _then(_self.copyWith(
      state: null == state
          ? _self.state
          : state // ignore: cast_nullable_to_non_nullable
              as CallState,
      callId: freezed == callId
          ? _self.callId
          : callId // ignore: cast_nullable_to_non_nullable
              as String?,
      contactId: freezed == contactId
          ? _self.contactId
          : contactId // ignore: cast_nullable_to_non_nullable
              as String?,
      contactName: freezed == contactName
          ? _self.contactName
          : contactName // ignore: cast_nullable_to_non_nullable
              as String?,
      callType: freezed == callType
          ? _self.callType
          : callType // ignore: cast_nullable_to_non_nullable
              as CallType?,
      isGroupCall: null == isGroupCall
          ? _self.isGroupCall
          : isGroupCall // ignore: cast_nullable_to_non_nullable
              as bool,
      participants: null == participants
          ? _self.participants
          : participants // ignore: cast_nullable_to_non_nullable
              as List<String>,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      duration: null == duration
          ? _self.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as int,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      direction: null == direction
          ? _self.direction
          : direction // ignore: cast_nullable_to_non_nullable
              as CallDirection,
      callerPhoto: freezed == callerPhoto
          ? _self.callerPhoto
          : callerPhoto // ignore: cast_nullable_to_non_nullable
              as ProfileImageModel?,
      callerDisplayName: freezed == callerDisplayName
          ? _self.callerDisplayName
          : callerDisplayName // ignore: cast_nullable_to_non_nullable
              as String?,
      callerMetadata: freezed == callerMetadata
          ? _self.callerMetadata
          : callerMetadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// Adds pattern-matching-related methods to [CallStateData].
extension CallStateDataPatterns on CallStateData {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_CallStateData value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CallStateData() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_CallStateData value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CallStateData():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_CallStateData value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CallStateData() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            CallState state,
            String? callId,
            String? contactId,
            String? contactName,
            CallType? callType,
            bool isGroupCall,
            List<String> participants,
            DateTime? startTime,
            int duration,
            String? error,
            CallDirection direction,
            ProfileImageModel? callerPhoto,
            String? callerDisplayName,
            Map<String, dynamic>? callerMetadata)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CallStateData() when $default != null:
        return $default(
            _that.state,
            _that.callId,
            _that.contactId,
            _that.contactName,
            _that.callType,
            _that.isGroupCall,
            _that.participants,
            _that.startTime,
            _that.duration,
            _that.error,
            _that.direction,
            _that.callerPhoto,
            _that.callerDisplayName,
            _that.callerMetadata);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            CallState state,
            String? callId,
            String? contactId,
            String? contactName,
            CallType? callType,
            bool isGroupCall,
            List<String> participants,
            DateTime? startTime,
            int duration,
            String? error,
            CallDirection direction,
            ProfileImageModel? callerPhoto,
            String? callerDisplayName,
            Map<String, dynamic>? callerMetadata)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CallStateData():
        return $default(
            _that.state,
            _that.callId,
            _that.contactId,
            _that.contactName,
            _that.callType,
            _that.isGroupCall,
            _that.participants,
            _that.startTime,
            _that.duration,
            _that.error,
            _that.direction,
            _that.callerPhoto,
            _that.callerDisplayName,
            _that.callerMetadata);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            CallState state,
            String? callId,
            String? contactId,
            String? contactName,
            CallType? callType,
            bool isGroupCall,
            List<String> participants,
            DateTime? startTime,
            int duration,
            String? error,
            CallDirection direction,
            ProfileImageModel? callerPhoto,
            String? callerDisplayName,
            Map<String, dynamic>? callerMetadata)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CallStateData() when $default != null:
        return $default(
            _that.state,
            _that.callId,
            _that.contactId,
            _that.contactName,
            _that.callType,
            _that.isGroupCall,
            _that.participants,
            _that.startTime,
            _that.duration,
            _that.error,
            _that.direction,
            _that.callerPhoto,
            _that.callerDisplayName,
            _that.callerMetadata);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _CallStateData implements CallStateData {
  const _CallStateData(
      {this.state = CallState.idle,
      this.callId,
      this.contactId,
      this.contactName,
      this.callType,
      this.isGroupCall = false,
      final List<String> participants = const [],
      this.startTime,
      this.duration = 0,
      this.error,
      this.direction = CallDirection.outgoing,
      this.callerPhoto,
      this.callerDisplayName,
      final Map<String, dynamic>? callerMetadata})
      : _participants = participants,
        _callerMetadata = callerMetadata;

  @override
  @JsonKey()
  final CallState state;
  @override
  final String? callId;
  @override
  final String? contactId;
  @override
  final String? contactName;
  @override
  final CallType? callType;
  @override
  @JsonKey()
  final bool isGroupCall;
  final List<String> _participants;
  @override
  @JsonKey()
  List<String> get participants {
    if (_participants is EqualUnmodifiableListView) return _participants;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_participants);
  }

  @override
  final DateTime? startTime;
  @override
  @JsonKey()
  final int duration;
  @override
  final String? error;
  @override
  @JsonKey()
  final CallDirection direction;
// Caller profile data fields
  @override
  final ProfileImageModel? callerPhoto;
  @override
  final String? callerDisplayName;
  final Map<String, dynamic>? _callerMetadata;
  @override
  Map<String, dynamic>? get callerMetadata {
    final value = _callerMetadata;
    if (value == null) return null;
    if (_callerMetadata is EqualUnmodifiableMapView) return _callerMetadata;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  /// Create a copy of CallStateData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CallStateDataCopyWith<_CallStateData> get copyWith =>
      __$CallStateDataCopyWithImpl<_CallStateData>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CallStateData &&
            (identical(other.state, state) || other.state == state) &&
            (identical(other.callId, callId) || other.callId == callId) &&
            (identical(other.contactId, contactId) ||
                other.contactId == contactId) &&
            (identical(other.contactName, contactName) ||
                other.contactName == contactName) &&
            (identical(other.callType, callType) ||
                other.callType == callType) &&
            (identical(other.isGroupCall, isGroupCall) ||
                other.isGroupCall == isGroupCall) &&
            const DeepCollectionEquality()
                .equals(other._participants, _participants) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.direction, direction) ||
                other.direction == direction) &&
            (identical(other.callerPhoto, callerPhoto) ||
                other.callerPhoto == callerPhoto) &&
            (identical(other.callerDisplayName, callerDisplayName) ||
                other.callerDisplayName == callerDisplayName) &&
            const DeepCollectionEquality()
                .equals(other._callerMetadata, _callerMetadata));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      state,
      callId,
      contactId,
      contactName,
      callType,
      isGroupCall,
      const DeepCollectionEquality().hash(_participants),
      startTime,
      duration,
      error,
      direction,
      callerPhoto,
      callerDisplayName,
      const DeepCollectionEquality().hash(_callerMetadata));

  @override
  String toString() {
    return 'CallStateData(state: $state, callId: $callId, contactId: $contactId, contactName: $contactName, callType: $callType, isGroupCall: $isGroupCall, participants: $participants, startTime: $startTime, duration: $duration, error: $error, direction: $direction, callerPhoto: $callerPhoto, callerDisplayName: $callerDisplayName, callerMetadata: $callerMetadata)';
  }
}

/// @nodoc
abstract mixin class _$CallStateDataCopyWith<$Res>
    implements $CallStateDataCopyWith<$Res> {
  factory _$CallStateDataCopyWith(
          _CallStateData value, $Res Function(_CallStateData) _then) =
      __$CallStateDataCopyWithImpl;
  @override
  @useResult
  $Res call(
      {CallState state,
      String? callId,
      String? contactId,
      String? contactName,
      CallType? callType,
      bool isGroupCall,
      List<String> participants,
      DateTime? startTime,
      int duration,
      String? error,
      CallDirection direction,
      ProfileImageModel? callerPhoto,
      String? callerDisplayName,
      Map<String, dynamic>? callerMetadata});
}

/// @nodoc
class __$CallStateDataCopyWithImpl<$Res>
    implements _$CallStateDataCopyWith<$Res> {
  __$CallStateDataCopyWithImpl(this._self, this._then);

  final _CallStateData _self;
  final $Res Function(_CallStateData) _then;

  /// Create a copy of CallStateData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? state = null,
    Object? callId = freezed,
    Object? contactId = freezed,
    Object? contactName = freezed,
    Object? callType = freezed,
    Object? isGroupCall = null,
    Object? participants = null,
    Object? startTime = freezed,
    Object? duration = null,
    Object? error = freezed,
    Object? direction = null,
    Object? callerPhoto = freezed,
    Object? callerDisplayName = freezed,
    Object? callerMetadata = freezed,
  }) {
    return _then(_CallStateData(
      state: null == state
          ? _self.state
          : state // ignore: cast_nullable_to_non_nullable
              as CallState,
      callId: freezed == callId
          ? _self.callId
          : callId // ignore: cast_nullable_to_non_nullable
              as String?,
      contactId: freezed == contactId
          ? _self.contactId
          : contactId // ignore: cast_nullable_to_non_nullable
              as String?,
      contactName: freezed == contactName
          ? _self.contactName
          : contactName // ignore: cast_nullable_to_non_nullable
              as String?,
      callType: freezed == callType
          ? _self.callType
          : callType // ignore: cast_nullable_to_non_nullable
              as CallType?,
      isGroupCall: null == isGroupCall
          ? _self.isGroupCall
          : isGroupCall // ignore: cast_nullable_to_non_nullable
              as bool,
      participants: null == participants
          ? _self._participants
          : participants // ignore: cast_nullable_to_non_nullable
              as List<String>,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      duration: null == duration
          ? _self.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as int,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      direction: null == direction
          ? _self.direction
          : direction // ignore: cast_nullable_to_non_nullable
              as CallDirection,
      callerPhoto: freezed == callerPhoto
          ? _self.callerPhoto
          : callerPhoto // ignore: cast_nullable_to_non_nullable
              as ProfileImageModel?,
      callerDisplayName: freezed == callerDisplayName
          ? _self.callerDisplayName
          : callerDisplayName // ignore: cast_nullable_to_non_nullable
              as String?,
      callerMetadata: freezed == callerMetadata
          ? _self._callerMetadata
          : callerMetadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

// dart format on
