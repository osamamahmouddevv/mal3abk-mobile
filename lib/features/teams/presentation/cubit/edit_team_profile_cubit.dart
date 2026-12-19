import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/models/team_profile_model.dart';
import '../../data/models/update_team_profile_request_body.dart';
import '../../domain/use_cases/update_team_profile_use_case.dart';
import 'edit_team_profile_state.dart';

class EditTeamProfileCubit extends Cubit<EditTeamProfileState>
    with SafeEmitCubitMixin<EditTeamProfileState> {
  EditTeamProfileCubit({required this.updateTeamProfileUseCase})
    : super(const EditTeamProfileState.initial());

  final UpdateTeamProfileUseCase updateTeamProfileUseCase;

  Future<void> save({
    required TeamProfileModel profile,
    required UpdateTeamProfileRequestBody body,
    Uint8List? logoBytes,
    required bool removeLogo,
  }) async {
    if (state is EditTeamProfileLoading) return;
    if (body.name.trim().length < 2 ||
        body.name.trim().length > 100 ||
        body.city.trim().isEmpty ||
        body.governorate.trim().isEmpty) {
      emitIfOpen(
        const EditTeamProfileState.error('teams.edit_profile.invalid_fields'),
      );
      return;
    }

    emitIfOpen(const EditTeamProfileState.loading());
    final result = await updateTeamProfileUseCase(
      profile: profile,
      body: body,
      logoBytes: logoBytes,
      removeLogo: removeLogo,
    );
    result.when(
      success: (_) => emitIfOpen(const EditTeamProfileState.success()),
      failure: (failure) =>
          emitIfOpen(EditTeamProfileState.error(failure.message)),
    );
  }
}
