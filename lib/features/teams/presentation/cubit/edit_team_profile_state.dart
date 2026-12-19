import 'package:freezed_annotation/freezed_annotation.dart';

part 'edit_team_profile_state.freezed.dart';

@freezed
sealed class EditTeamProfileState with _$EditTeamProfileState {
  const factory EditTeamProfileState.initial() = EditTeamProfileInitial;
  const factory EditTeamProfileState.loading() = EditTeamProfileLoading;
  const factory EditTeamProfileState.success() = EditTeamProfileSuccess;
  const factory EditTeamProfileState.error(String message) =
      EditTeamProfileError;
}
