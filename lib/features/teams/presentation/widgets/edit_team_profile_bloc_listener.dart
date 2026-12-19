import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_top_snack_bar.dart';
import '../cubit/edit_team_profile_cubit.dart';
import '../cubit/edit_team_profile_state.dart';

class EditTeamProfileBlocListener extends StatelessWidget {
  const EditTeamProfileBlocListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<EditTeamProfileCubit, EditTeamProfileState>(
      listener: (context, state) {
        switch (state) {
          case EditTeamProfileSuccess():
            AppTopSnackBar.showSuccess(
              context,
              'teams.edit_profile.saved'.tr(context: context),
            );
            Navigator.of(context).pop(true);
          case EditTeamProfileError(:final message):
            AppTopSnackBar.showError(context, message.tr(context: context));
          default:
            break;
        }
      },
      child: child,
    );
  }
}
