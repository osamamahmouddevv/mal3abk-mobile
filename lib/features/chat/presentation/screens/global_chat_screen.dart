// The chat composer contains runtime styling values from ScreenUtil/theme.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../cubit/global_chat_cubit.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_loading_skeleton_widget.dart';
import 'team_chat_screen.dart';
import 'chat_settings_screen.dart';
import '../../../../core/routes/routes.dart';

class GlobalChatScreen extends StatefulWidget {
  const GlobalChatScreen({super.key});

  @override
  State<GlobalChatScreen> createState() => _GlobalChatScreenState();
}

class _GlobalChatScreenState extends State<GlobalChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBackground,
    appBar: AppBar(
      title: Text('المحادثة العامة', style: AppTextStyles.font18SemiBold),
      centerTitle: true,
      backgroundColor: AppColors.pageBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      actions: [
        IconButton(
          tooltip: 'إعدادات الشات',
          onPressed: () => Navigator.pushNamed(
            context,
            AppRoutes.chatSettings,
            arguments: const ChatSettingsArgs.global(),
          ),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.goldLight,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.goldDark,
                  size: 20.w,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'احترم الجميع. الرسائل المخالفة يتم حذفها ومراجعتها.',
                    style: AppTextStyles.font13Regular,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<GlobalChatCubit, GlobalChatState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const ChatLoadingSkeletonWidget();
              }
              if (state.messages.isEmpty) {
                return const ChatEmptyState(
                  title: 'المحادثة لسه فاضية',
                  subtitle: 'ابدأ موضوع مفيد مع لاعبين ملعبك في كل مصر.',
                );
              }
              return ListView.builder(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 18.h),
                itemCount: state.messages.length,
                itemBuilder: (_, index) {
                  final message = state.messages[index];
                  return TweenAnimationBuilder<double>(
                    key: ValueKey(message.id),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 360),
                    curve: Curves.easeOutCubic,
                    builder: (_, value, child) => Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, (1 - value) * 12.h),
                        child: child,
                      ),
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        constraints: BoxConstraints(maxWidth: 300.w),
                        margin: EdgeInsets.only(bottom: 10.h),
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadiusDirectional.only(
                            topStart: Radius.circular(18.r),
                            topEnd: Radius.circular(18.r),
                            bottomEnd: Radius.circular(18.r),
                            bottomStart: Radius.circular(5.r),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.navyShadow12,
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Text(
                          message.body,
                          style: AppTextStyles.font15Regular,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 14.h),
            child: ChatComposer(
              controller: _controller,
              onSend: () {
                final text = _controller.text;
                _controller.clear();
                context.read<GlobalChatCubit>().send(text);
              },
            ),
          ),
        ),
      ],
    ),
  );
}
