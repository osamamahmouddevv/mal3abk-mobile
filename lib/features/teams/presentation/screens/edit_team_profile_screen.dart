import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../data/models/team_profile_model.dart';
import '../widgets/edit_team_profile_bloc_listener.dart';
import '../widgets/edit_team_profile_form_widget.dart';

class EditTeamProfileScreen extends StatelessWidget {
  const EditTeamProfileScreen({required this.profile, super.key});

  final TeamProfileModel profile;

  @override
  Widget build(BuildContext context) {
    return EditTeamProfileBlocListener(
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: CustomAppBarWidget(
          title: 'teams.edit_profile.title'.tr(context: context),
        ),
        body: EditTeamProfileFormWidget(profile: profile),
      ),
    );
  }
}
