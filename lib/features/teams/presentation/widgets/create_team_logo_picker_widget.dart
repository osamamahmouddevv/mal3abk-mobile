import 'package:easy_localization/easy_localization.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/initials_avatar_widget.dart';

class CreateTeamLogoPickerWidget extends StatelessWidget {
  const CreateTeamLogoPickerWidget({
    required this.initials,
    required this.imageBytes,
    required this.selectedColorIndex,
    required this.onPicked,
    required this.onColorSelected,
    super.key,
    this.existingImageUrl,
    this.onRemove,
  });

  final String initials;
  final Uint8List? imageBytes;
  final int selectedColorIndex;
  final ValueChanged<Uint8List> onPicked;
  final ValueChanged<int> onColorSelected;
  final String? existingImageUrl;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final resolvedExistingImageUrl = MediaUrl.resolve(existingImageUrl);
    Future<void> pickImage() async {
      try {
        final file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 90,
          requestFullMetadata: false,
        );
        if (file == null) return;
        onPicked(await file.readAsBytes());
      } on PlatformException {
        if (context.mounted) {
          AppTopSnackBar.showError(
            context,
            'errors.unknown'.tr(context: context),
          );
        }
      } catch (_) {
        if (context.mounted) {
          AppTopSnackBar.showError(
            context,
            'errors.unknown'.tr(context: context),
          );
        }
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'teams.create.logo_label'.tr(context: context),
                style: AppTextStyles.font16Bold.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              hSpace(8),
              Wrap(
                spacing: 5.w,
                runSpacing: 6.h,
                children: [
                  for (
                    var index = 0;
                    index < AppColors.teamCreationPalette.length;
                    index++
                  )
                    InkResponse(
                      onTap: () => onColorSelected(index),
                      radius: 21.r,
                      child: Container(
                        width: 32.r,
                        height: 32.r,
                        padding: EdgeInsets.all(2.r),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: index == selectedColorIndex
                                ? AppColors.brandNavy
                                : AppColors.borderInput,
                            width: index == selectedColorIndex ? 2 : 1,
                          ),
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.teamCreationPalette[index],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              hSpace(6),
              InkWell(
                onTap: pickImage,
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: Text(
                    'teams.create.upload_logo'.tr(context: context),
                    style: AppTextStyles.font12SemiBold.copyWith(
                      color: AppColors.brandNavy,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              if (onRemove != null && resolvedExistingImageUrl != null) ...[
                hSpace(4),
                InkWell(
                  onTap: onRemove,
                  child: Text(
                    'teams.edit_profile.remove_logo'.tr(context: context),
                    style: AppTextStyles.font12SemiBold.copyWith(
                      color: AppColors.redText,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        vSpace(12),
        GestureDetector(
          onTap: pickImage,
          child: ClipOval(
            child: imageBytes != null
                ? Image.memory(
                    imageBytes!,
                    width: 92.r,
                    height: 92.r,
                    fit: BoxFit.cover,
                  )
                : resolvedExistingImageUrl != null
                ? CachedNetworkImage(
                    imageUrl: resolvedExistingImageUrl,
                    width: 92.r,
                    height: 92.r,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => InitialsAvatarWidget(
                      initials: initials,
                      color: AppColors.teamCreationPalette[selectedColorIndex],
                      size: 92,
                      textStyle: AppTextStyles.font26Bold.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    placeholder: (_, _) => InitialsAvatarWidget(
                      initials: initials,
                      color: AppColors.teamCreationPalette[selectedColorIndex],
                      size: 92,
                      textStyle: AppTextStyles.font26Bold.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  )
                : InitialsAvatarWidget(
                    initials: initials,
                    color: AppColors.teamCreationPalette[selectedColorIndex],
                    size: 92,
                    textStyle: AppTextStyles.font26Bold.copyWith(
                      color: AppColors.white,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
