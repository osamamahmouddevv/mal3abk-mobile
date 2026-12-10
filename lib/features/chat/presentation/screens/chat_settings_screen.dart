import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../cubit/global_chat_cubit.dart';
import '../cubit/team_chat_cubit.dart';
import '../widgets/chat_loading_skeleton_widget.dart';

class ChatSettingsArgs {
  const ChatSettingsArgs.global() : isGlobal = true, teamId = null;
  const ChatSettingsArgs.team(this.teamId) : isGlobal = false;

  final bool isGlobal;
  final String? teamId;
}

class ChatSettingsScreen extends StatelessWidget {
  const ChatSettingsScreen({required this.args, super.key});

  final ChatSettingsArgs args;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBackground,
    appBar: AppBar(
      title: Text('إعدادات الشات', style: AppTextStyles.font18SemiBold),
      centerTitle: true,
      backgroundColor: AppColors.pageBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    body: SafeArea(
      child: args.isGlobal
          ? BlocBuilder<GlobalChatCubit, GlobalChatState>(
              builder: (context, state) => state.isLoading
                  ? const ChatSettingsLoadingSkeletonWidget()
                  : _SettingsContent(args: args),
            )
          : BlocBuilder<TeamChatCubit, TeamChatState>(
              builder: (context, state) => state.isLoading
                  ? const ChatSettingsLoadingSkeletonWidget()
                  : _SettingsContent(args: args),
            ),
    ),
  );
}

class _SettingsContent extends StatelessWidget {
  const _SettingsContent({required this.args});
  final ChatSettingsArgs args;

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
    children: [
      const _SectionTitle('الإشعارات'),
      _SettingsCard(
        child: args.isGlobal
            ? BlocBuilder<GlobalChatCubit, GlobalChatState>(
                builder: (context, state) => _MuteTile(
                  isMuted: state.isMuted,
                  onChanged: (_) =>
                      context.read<GlobalChatCubit>().toggleMute(),
                  label: 'كتم إشعارات الشات العام',
                ),
              )
            : BlocBuilder<TeamChatCubit, TeamChatState>(
                builder: (context, state) => _MuteTile(
                  isMuted: state.isMuted,
                  onChanged: (_) => context.read<TeamChatCubit>().toggleMute(),
                  label: 'كتم إشعارات الفريق',
                ),
              ),
      ),
      SizedBox(height: 28.h),
      const _SectionTitle('سياسات الجروب'),
      const _SettingsCard(
        child: Column(
          children: [
            _PolicyRow(
              icon: Icons.volunteer_activism_outlined,
              text: 'احترم كل أفراد الجروب وتكلم بأسلوب لائق.',
            ),
            _PolicyRow(
              icon: Icons.block_outlined,
              text: 'ممنوع الشتائم أو المحتوى المخِل أو أي إساءة.',
            ),
            _PolicyRow(
              icon: Icons.campaign_outlined,
              text: 'ممنوع السبام والإعلانات غير المصرّح بها.',
            ),
            _PolicyRow(
              icon: Icons.lock_outline,
              text: 'لا تشارك أرقام الهاتف أو أي بيانات شخصية.',
            ),
            _PolicyRow(
              icon: Icons.flag_outlined,
              text: 'استخدم الإبلاغ عند وجود رسالة مخالفة.',
            ),
          ],
        ),
      ),
      SizedBox(height: 16.h),
      Text(
        'الرسائل المخالفة قد تُحذف، وقد يتم إيقاف صاحبها من الشات بواسطة الإدارة.',
        textAlign: TextAlign.center,
        style: AppTextStyles.font13Regular.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: 4.w, bottom: 10.h),
    child: Text(text, style: AppTextStyles.font16SemiBold),
  );
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20.r),
      boxShadow: const [
        BoxShadow(
          color: AppColors.navyShadow12,
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: child,
  );
}

class _MuteTile extends StatelessWidget {
  const _MuteTile({
    required this.isMuted,
    required this.onChanged,
    required this.label,
  });
  final bool isMuted;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    value: isMuted,
    onChanged: onChanged,
    title: Text(label, style: AppTextStyles.font15SemiBold),
    subtitle: Text(
      'الرسائل تظل موجودة داخل الشات',
      style: AppTextStyles.font13Regular,
    ),
    secondary: Icon(
      isMuted
          ? Icons.notifications_off_outlined
          : Icons.notifications_none_outlined,
      color: AppColors.brandNavy,
    ),
  );
}

class _PolicyRow extends StatelessWidget {
  const _PolicyRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21.w, color: AppColors.brandRed),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.font14Regular,
            textAlign: TextAlign.start,
          ),
        ),
      ],
    ),
  );
}
