import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../domain/repos/profile_repo.dart';
import 'public_player_profile_state.dart';

class PublicPlayerProfileCubit extends Cubit<PublicPlayerProfileState>
    with SafeEmitCubitMixin<PublicPlayerProfileState> {
  PublicPlayerProfileCubit({required this.profileRepo})
    : super(const PublicPlayerProfileInitial());

  final ProfileRepo profileRepo;

  Future<void> load(String playerId) async {
    emitIfOpen(const PublicPlayerProfileLoading());
    final result = await profileRepo.getPlayerProfile(playerId);
    result.when(
      success: (profile) => emitIfOpen(PublicPlayerProfileSuccess(profile)),
      failure: (failure) =>
          emitIfOpen(PublicPlayerProfileError(failure.message)),
    );
  }
}
