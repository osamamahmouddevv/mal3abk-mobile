import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/bottom_action_bar_widget.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../../../reference/data/models/governorate_model.dart';
import '../../../reference/presentation/widgets/governorate_area_picker_bloc_builder.dart';
import '../../data/models/team_profile_model.dart';
import '../../data/models/update_team_profile_request_body.dart';
import '../cubit/edit_team_profile_cubit.dart';
import 'create_team_logo_picker_widget.dart';
import 'edit_team_profile_submit_bloc_builder.dart';

class EditTeamProfileFormWidget extends HookWidget {
  const EditTeamProfileFormWidget({required this.profile, super.key});

  final TeamProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final nameController = useTextEditingController(text: profile.name);
    final descriptionController = useTextEditingController(
      text: profile.description ?? '',
    );
    final governorate = useMemoized(
      () => ValueNotifier<GovernorateModel?>(null),
    );
    final area = useMemoized(() => ValueNotifier<String?>(profile.district));
    final logoBytes = useState<Uint8List?>(null);
    final removeLogo = useState(false);
    final initialColorIndex = AppColors.teamCreationPaletteHex.indexWhere(
      (color) => color.toUpperCase() == profile.teamColor?.toUpperCase(),
    );
    final selectedColorIndex = useState(
      initialColorIndex < 0
          ? AppColors.teamCreationPaletteHex.indexOf('#D63B2F')
          : initialColorIndex,
    );

    useEffect(
      () => () {
        governorate.dispose();
        area.dispose();
      },
      const [],
    );

    final selectedGovernorate = useValueListenable(governorate);
    return Form(
      key: formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 18.h),
              children: [
                CreateTeamLogoPickerWidget(
                  initials: nameController.text.trim().isEmpty
                      ? '؟'
                      : nameController.text.initials,
                  imageBytes: logoBytes.value,
                  existingImageUrl: removeLogo.value ? null : profile.logoUrl,
                  selectedColorIndex: selectedColorIndex.value,
                  onPicked: (bytes) {
                    logoBytes.value = bytes;
                    removeLogo.value = false;
                  },
                  onColorSelected: (index) => selectedColorIndex.value = index,
                  onRemove: profile.logoUrl == null
                      ? null
                      : () {
                          logoBytes.value = null;
                          removeLogo.value = true;
                        },
                ),
                hSpace(18),
                CustomTextFormField(
                  labelText: '${'teams.create.name'.tr(context: context)} *',
                  controller: nameController,
                  hintText: 'teams.create.name_hint'.tr(context: context),
                  inputFormatters: [LengthLimitingTextInputFormatter(100)],
                  validator: (value) => (value?.trim().length ?? 0) < 2
                      ? 'teams.edit_profile.invalid_name'.tr(context: context)
                      : null,
                ),
                hSpace(14),
                CustomTextFormField(
                  labelText: 'teams.create.bio'.tr(context: context),
                  controller: descriptionController,
                  hintText: 'teams.create.bio_hint'.tr(context: context),
                  minLines: 2,
                  maxLines: 3,
                  inputFormatters: [LengthLimitingTextInputFormatter(500)],
                ),
                hSpace(14),
                GovernorateAreaPickerBlocBuilder(
                  label: 'teams.create.area'.tr(context: context),
                  governorate: governorate,
                  area: area,
                  initialCity: profile.governorate,
                  initialArea: profile.district,
                ),
                hSpace(18),
              ],
            ),
          ),
          BottomActionBarWidget(
            child: EditTeamProfileSubmitBlocBuilder(
              onSubmit: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final selected = selectedGovernorate;
                final city = selected?.nameAr ?? profile.city;
                final governorateName = selected?.nameAr ?? profile.governorate;
                final district = area.value?.trim();
                context.read<EditTeamProfileCubit>().save(
                  profile: profile,
                  body: UpdateTeamProfileRequestBody(
                    name: nameController.text,
                    description: descriptionController.text,
                    city: city,
                    governorate: governorateName,
                    district: district == null || district.isEmpty
                        ? null
                        : district,
                    logoMediaId: null,
                    removeLogo: removeLogo.value,
                    teamColor: AppColors
                        .teamCreationPaletteHex[selectedColorIndex.value],
                    isPublic: profile.isPublic,
                    isRecruiting: profile.isRecruiting,
                    isOpenForChallenges: profile.isOpenForChallenges,
                  ),
                  logoBytes: logoBytes.value,
                  removeLogo: removeLogo.value,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
