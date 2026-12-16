import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/global_chat_cubit.dart';
import '../cubit/team_chat_cubit.dart';
import '../screens/chat_settings_args.dart';
import 'chat_settings_switch_tile_widget.dart';

class ChatSettingsNotificationsWidget extends StatelessWidget {
  const ChatSettingsNotificationsWidget({required this.args, super.key});

  final ChatSettingsArgs args;

  @override
  Widget build(BuildContext context) => args.isGlobal
      ? BlocBuilder<GlobalChatCubit, GlobalChatState>(
          builder: (context, state) => Column(
            children: [
              ChatSettingsSwitchTileWidget(
                label: 'chat.settings_mute_global',
                value: state.isMuted,
                onChanged: (_) => context.read<GlobalChatCubit>().toggleMute(),
              ),
              if (args.teamId != null)
                ChatSettingsSwitchTileWidget(
                  label: 'chat.settings_mute_team',
                  value: state.isTeamMuted,
                  onChanged: (_) => context
                      .read<GlobalChatCubit>()
                      .toggleTeamMute(args.teamId!),
                ),
            ],
          ),
        )
      : BlocBuilder<TeamChatCubit, TeamChatState>(
          builder: (context, state) => Column(
            children: [
              ChatSettingsSwitchTileWidget(
                label: 'chat.settings_mute_global',
                value: state.isGlobalMuted,
                onChanged: (_) =>
                    context.read<TeamChatCubit>().toggleGlobalMute(),
              ),
              ChatSettingsSwitchTileWidget(
                label: 'chat.settings_mute_team',
                value: state.isMuted,
                onChanged: (_) => context.read<TeamChatCubit>().toggleMute(),
              ),
            ],
          ),
        );
}
