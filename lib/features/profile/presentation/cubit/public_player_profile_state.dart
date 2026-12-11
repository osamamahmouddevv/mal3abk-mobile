import '../../data/models/public_player_profile_model.dart';

sealed class PublicPlayerProfileState {
  const PublicPlayerProfileState();
}

class PublicPlayerProfileInitial extends PublicPlayerProfileState {
  const PublicPlayerProfileInitial();
}

class PublicPlayerProfileLoading extends PublicPlayerProfileState {
  const PublicPlayerProfileLoading();
}

class PublicPlayerProfileSuccess extends PublicPlayerProfileState {
  const PublicPlayerProfileSuccess(this.profile);

  final PublicPlayerProfileModel profile;
}

class PublicPlayerProfileError extends PublicPlayerProfileState {
  const PublicPlayerProfileError(this.message);

  final String message;
}
