import 'package:flutter/material.dart';

import '../widgets/pitch_and_time_bloc_builder.dart';

/// Which venue to book, its name for the header, and the pitch to open on.
class PitchAndTimeArgs {
  const PitchAndTimeArgs({
    required this.venueId,
    required this.venueName,
    this.pitchIndex = 0,
    this.initialPitchId,
    this.initialDayIndex = 0,
    this.initialStartUtc,
    this.matchId,
    this.teamId,
  });

  final String venueId;
  final String venueName;
  final int pitchIndex;
  final String? initialPitchId;
  final int initialDayIndex;
  final DateTime? initialStartUtc;
  final String? matchId;
  final String? teamId;
}

class PitchAndTimeScreen extends StatelessWidget {
  const PitchAndTimeScreen({required this.args, super.key});

  final PitchAndTimeArgs args;

  @override
  Widget build(BuildContext context) => PitchAndTimeBlocBuilder(
    venueId: args.venueId,
    venueName: args.venueName,
    pitchIndex: args.pitchIndex,
    initialPitchId: args.initialPitchId,
    initialDayIndex: args.initialDayIndex,
    initialStartUtc: args.initialStartUtc,
    matchId: args.matchId,
    teamId: args.teamId,
  );
}
