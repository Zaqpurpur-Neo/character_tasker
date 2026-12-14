import 'dart:async';

import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/shared/utils/format_duration.dart';

import 'package:flutter/material.dart';

class TimerText extends StatefulWidget {
  final Character character;

  const TimerText({super.key, required this.character});

  @override
  State<TimerText> createState() => _TimerTextState();
}

class _TimerTextState extends State<TimerText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.character.state == CharacterState.progress) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final elapsedSeconds =
        widget.character.totalWorkedSeconds +
        (widget.character.state == CharacterState.progress &&
                widget.character.startedAt != null
            ? now.difference(widget.character.startedAt!).inSeconds
            : 0);

    return Text(
      formatDuration(Duration(seconds: elapsedSeconds)),
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.bold,
        fontFeatures: const [
          FontFeature.tabularFigures(),
        ], // Prevents jittering
        letterSpacing: 1.2,
      ),
    );
  }
}
