// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edit_team_profile_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EditTeamProfileState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditTeamProfileState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EditTeamProfileState()';
}


}

/// @nodoc
class $EditTeamProfileStateCopyWith<$Res>  {
$EditTeamProfileStateCopyWith(EditTeamProfileState _, $Res Function(EditTeamProfileState) __);
}


/// Adds pattern-matching-related methods to [EditTeamProfileState].
extension EditTeamProfileStatePatterns on EditTeamProfileState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( EditTeamProfileInitial value)?  initial,TResult Function( EditTeamProfileLoading value)?  loading,TResult Function( EditTeamProfileSuccess value)?  success,TResult Function( EditTeamProfileError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case EditTeamProfileInitial() when initial != null:
return initial(_that);case EditTeamProfileLoading() when loading != null:
return loading(_that);case EditTeamProfileSuccess() when success != null:
return success(_that);case EditTeamProfileError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( EditTeamProfileInitial value)  initial,required TResult Function( EditTeamProfileLoading value)  loading,required TResult Function( EditTeamProfileSuccess value)  success,required TResult Function( EditTeamProfileError value)  error,}){
final _that = this;
switch (_that) {
case EditTeamProfileInitial():
return initial(_that);case EditTeamProfileLoading():
return loading(_that);case EditTeamProfileSuccess():
return success(_that);case EditTeamProfileError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( EditTeamProfileInitial value)?  initial,TResult? Function( EditTeamProfileLoading value)?  loading,TResult? Function( EditTeamProfileSuccess value)?  success,TResult? Function( EditTeamProfileError value)?  error,}){
final _that = this;
switch (_that) {
case EditTeamProfileInitial() when initial != null:
return initial(_that);case EditTeamProfileLoading() when loading != null:
return loading(_that);case EditTeamProfileSuccess() when success != null:
return success(_that);case EditTeamProfileError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function()?  success,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case EditTeamProfileInitial() when initial != null:
return initial();case EditTeamProfileLoading() when loading != null:
return loading();case EditTeamProfileSuccess() when success != null:
return success();case EditTeamProfileError() when error != null:
return error(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function()  success,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case EditTeamProfileInitial():
return initial();case EditTeamProfileLoading():
return loading();case EditTeamProfileSuccess():
return success();case EditTeamProfileError():
return error(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function()?  success,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case EditTeamProfileInitial() when initial != null:
return initial();case EditTeamProfileLoading() when loading != null:
return loading();case EditTeamProfileSuccess() when success != null:
return success();case EditTeamProfileError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class EditTeamProfileInitial implements EditTeamProfileState {
  const EditTeamProfileInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditTeamProfileInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EditTeamProfileState.initial()';
}


}




/// @nodoc


class EditTeamProfileLoading implements EditTeamProfileState {
  const EditTeamProfileLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditTeamProfileLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EditTeamProfileState.loading()';
}


}




/// @nodoc


class EditTeamProfileSuccess implements EditTeamProfileState {
  const EditTeamProfileSuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditTeamProfileSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EditTeamProfileState.success()';
}


}




/// @nodoc


class EditTeamProfileError implements EditTeamProfileState {
  const EditTeamProfileError(this.message);
  

 final  String message;

/// Create a copy of EditTeamProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EditTeamProfileErrorCopyWith<EditTeamProfileError> get copyWith => _$EditTeamProfileErrorCopyWithImpl<EditTeamProfileError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditTeamProfileError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'EditTeamProfileState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $EditTeamProfileErrorCopyWith<$Res> implements $EditTeamProfileStateCopyWith<$Res> {
  factory $EditTeamProfileErrorCopyWith(EditTeamProfileError value, $Res Function(EditTeamProfileError) _then) = _$EditTeamProfileErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$EditTeamProfileErrorCopyWithImpl<$Res>
    implements $EditTeamProfileErrorCopyWith<$Res> {
  _$EditTeamProfileErrorCopyWithImpl(this._self, this._then);

  final EditTeamProfileError _self;
  final $Res Function(EditTeamProfileError) _then;

/// Create a copy of EditTeamProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(EditTeamProfileError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
