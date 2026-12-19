import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../cubit/edit_team_profile_cubit.dart';
import '../cubit/edit_team_profile_state.dart';

class EditTeamProfileSubmitBlocBuilder extends StatelessWidget {
  const EditTeamProfileSubmitBlocBuilder({required this.onSubmit, super.key});

  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EditTeamProfileCubit, EditTeamProfileState>(
      builder: (context, state) => CustomButton(
        text: 'teams.edit_profile.save'.tr(context: context),
        height: 52.h,
        borderRadius: 16,
        boxShadow: AppShadows.redGlow,
        isLoading: state is EditTeamProfileLoading,
        textStyle: AppTextStyles.font16Bold.copyWith(color: AppColors.white),
        onTap: onSubmit,
      ),
    );
  }
}
