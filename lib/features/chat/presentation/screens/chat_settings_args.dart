class ChatSettingsArgs {
  const ChatSettingsArgs.global({this.teamId}) : isGlobal = true;
  const ChatSettingsArgs.team(this.teamId) : isGlobal = false;

  final bool isGlobal;
  final String? teamId;
}
