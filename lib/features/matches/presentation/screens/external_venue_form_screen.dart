import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/location/map_link.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/egyptian_phone_input_formatter.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../../../../core/widgets/bottom_action_bar_widget.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../../data/models/external_venue_model.dart';
import '../../../../core/styles/app_icons.dart';

/// Adds a pitch that isn't on Mal3abk: its name, the number to call and where
/// it is. The player drags the map until the pin sits on the pitch.
class ExternalVenueFormScreen extends HookWidget {
  const ExternalVenueFormScreen({this.initialName, super.key});

  final String? initialName;

  static Future<ExternalVenueModel?> open(
    BuildContext context, {
    String? initialName,
  }) => Navigator.of(context).push<ExternalVenueModel>(
    MaterialPageRoute(
      builder: (_) => ExternalVenueFormScreen(initialName: initialName),
    ),
  );

  @override
  Widget build(BuildContext context) {
    String t(String key) => 'matches.venue.$key'.tr(context: context);
    final name = useTextEditingController(text: initialName?.trim() ?? '');
    final phone = useTextEditingController();
    final map = useState<GoogleMapController?>(null);
    final center = useState(
      LatLng(GeoPoint.cairo.latitude, GeoPoint.cairo.longitude),
    );
    // The pin counts only once the player moved the map or used their
    // location, so the default centre is never saved as the pitch by mistake.
    final pinned = useState(false);
    final touching = useRef(false);
    final locating = useState(false);
    final search = useTextEditingController();
    final searching = useState(false);
    final searchNote = useState<(bool, String)?>(null);
    useListenable(Listenable.merge([name, phone]));

    useEffect(() {
      sl<LocationService>().lastKnown().then((point) {
        // The player may have left before the location came back.
        if (!context.mounted) return;
        final controller = map.value;
        if (point == null || controller == null || pinned.value) return;
        controller.moveCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(point.latitude, point.longitude),
            15,
          ),
        );
      });
      return null;
    }, [map.value]);

    Future<void> useMyLocation() async {
      HapticFeedback.selectionClick();
      locating.value = true;
      final point = await sl<LocationService>().current(ask: true);
      // Leaving the screen disposes its state, so check before touching it.
      if (!context.mounted) return;
      locating.value = false;
      if (point == null) {
        AppTopSnackBar.showError(context, t('locate_failed'));
        return;
      }
      final target = LatLng(point.latitude, point.longitude);
      center.value = target;
      pinned.value = true;
      await map.value?.animateCamera(CameraUpdate.newLatLngZoom(target, 17));
    }

    Future<void> moveTo(GeoPoint point) async {
      final target = LatLng(point.latitude, point.longitude);
      center.value = target;
      pinned.value = true;
      await map.value?.animateCamera(CameraUpdate.newLatLngZoom(target, 17));
    }

    // A pasted map link (WhatsApp shares short maps.app.goo.gl ones) or a
    // place to look up with the phone's own geocoder.
    Future<void> findPlace([String? pasted]) async {
      final text = (pasted ?? search.text).trim();
      if (text.isEmpty || searching.value) return;
      FocusScope.of(context).unfocus();
      searching.value = true;
      searchNote.value = null;
      final isLink = MapLink.looksLikeLink(text);
      GeoPoint? point;
      String? placeName;
      if (isLink) {
        final found = await MapLink.resolve(text);
        point = found?.point;
        placeName = found?.placeName;
      } else {
        try {
          final results = await geocoding.Geocoding().locationFromAddress(text);
          if (results.isNotEmpty) {
            point = GeoPoint(
              latitude: results.first.latitude,
              longitude: results.first.longitude,
            );
          }
        } catch (_) {
          // No match or no geocoder on this phone: told below as "not found".
        }
      }
      if (!context.mounted) return;
      searching.value = false;
      if (point == null) {
        HapticFeedback.heavyImpact();
        searchNote.value = (false, t(isLink ? 'link_bad' : 'search_none'));
        return;
      }
      HapticFeedback.selectionClick();
      if (placeName != null && name.text.trim().isEmpty) name.text = placeName;
      searchNote.value = (true, t(isLink ? 'link_ok' : 'search_ok'));
      await moveTo(point);
    }

    Future<void> pasteLink() async {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text?.trim() ?? '';
      if (!context.mounted) return;
      if (text.isEmpty) {
        searchNote.value = (false, t('clipboard_empty'));
        return;
      }
      search.text = text;
      await findPlace(text);
    }

    void save() {
      final trimmed = name.text.trim();
      final normalized = ExternalVenueModel.normalizePhone(phone.text);
      final String? error;
      if (trimmed.length < ExternalVenueModel.minNameLength ||
          trimmed.length > ExternalVenueModel.maxNameLength) {
        error = t('name_required');
      } else if (normalized == null) {
        error = t('phone_required');
      } else if (!pinned.value) {
        error = t('pin_required');
      } else {
        error = null;
      }
      if (error != null) {
        HapticFeedback.heavyImpact();
        AppTopSnackBar.showError(context, error);
        return;
      }
      HapticFeedback.lightImpact();
      Navigator.of(context).pop(
        ExternalVenueModel(
          name: trimmed,
          latitude: double.parse(center.value.latitude.toStringAsFixed(6)),
          longitude: double.parse(center.value.longitude.toStringAsFixed(6)),
          phoneNumber: normalized!,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(title: t('add_title')),
      bottomNavigationBar: BottomActionBarWidget(
        child: CustomButton(
          text: t('use_this_pitch'),
          height: 50.h,
          borderRadius: 12,
          textStyle: AppTextStyles.font16Bold.copyWith(color: AppColors.white),
          onTap: save,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          children: [
            Text(t('add_note'), style: AppTextStyles.font13Regular),
            hSpace(14),
            CustomTextFormField(
              controller: name,
              labelText: t('name'),
              hintText: t('name_hint'),
            ),
            hSpace(12),
            CustomTextFormField(
              controller: phone,
              labelText: t('phone'),
              hintText: '010 1234 5678',
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              inputFormatters: const [EgyptianPhoneInputFormatter()],
            ),
            hSpace(18),
            Text(t('location'), style: AppTextStyles.font15Bold),
            hSpace(4),
            Text(
              pinned.value ? t('pin_set') : t('pin_hint'),
              style: AppTextStyles.font12Regular.copyWith(
                color: pinned.value
                    ? AppColors.successGreen
                    : AppColors.textSecondary,
              ),
            ),
            hSpace(10),
            CustomTextFormField(
              controller: search,
              hintText: t('search_place_hint'),
              prefixIcon: const Icon(AppIcons.searchRounded),
              suffixIcon: searching.value
                  ? Padding(
                      padding: EdgeInsets.all(14.r),
                      child: SizedBox.square(
                        dimension: 18.r,
                        child: const Mal3abakLoadingWidget(),
                      ),
                    )
                  : IconButton(
                      tooltip: t('paste_link'),
                      icon: const Icon(AppIcons.contentPasteRounded),
                      onPressed: pasteLink,
                    ),
              textInputAction: TextInputAction.search,
              onFieldSubmitted: (_) => findPlace(),
            ),
            if (searchNote.value case (final ok, final message)) ...[
              hSpace(6),
              Text(
                message,
                style: AppTextStyles.font12Regular.copyWith(
                  color: ok ? AppColors.successGreen : AppColors.redText,
                ),
              ),
            ],
            hSpace(10),
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: SizedBox(
                height: 300.h,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Listener(
                      onPointerDown: (_) => touching.value = true,
                      onPointerUp: (_) => touching.value = false,
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: center.value,
                          zoom: 12,
                        ),
                        gestureRecognizers: const {
                          Factory<OneSequenceGestureRecognizer>(
                            EagerGestureRecognizer.new,
                          ),
                        },
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        mapToolbarEnabled: false,
                        onMapCreated: (controller) => map.value = controller,
                        onCameraMove: (position) {
                          center.value = position.target;
                          if (touching.value) pinned.value = true;
                        },
                      ),
                    ),
                    IgnorePointer(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 36.r),
                        child: Icon(
                          AppIcons.locationOnRounded,
                          size: 44.r,
                          color: AppColors.brandRed,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      end: 10.w,
                      bottom: 10.h,
                      child: FloatingActionButton.small(
                        heroTag: null,
                        backgroundColor: AppColors.white,
                        foregroundColor: AppColors.brandNavy,
                        onPressed: locating.value ? null : useMyLocation,
                        tooltip: t('my_location'),
                        child: locating.value
                            ? SizedBox.square(
                                dimension: 18.r,
                                child: const Mal3abakLoadingWidget(),
                              )
                            : const Icon(AppIcons.myLocationRounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
