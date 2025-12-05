import 'package:flutter/material.dart';
import 'audio_controller.dart';

class AudioProgressBar extends StatelessWidget {
  const AudioProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: audio,
      builder: (_, __) {
        if (audio.total.inMilliseconds == 0) {
          return const SizedBox(height: 4);
        }

        return Column(
          children: [
            Slider(
              value: audio.position.inMilliseconds.toDouble(),
              max: audio.total.inMilliseconds.toDouble(),
              onChanged: (value) {
                //audio._player.seek(Duration(milliseconds: value.toInt()));
              },
              activeColor: const Color(0xFF43A047),
            ),
            Text(
              "${_fmt(audio.position)} / ${_fmt(audio.total)}",
              style: const TextStyle(fontSize: 12),
            )
          ],
        );
      },
    );
  }

  String _fmt(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inMinutes)}:${two(d.inSeconds % 60)}";
  }
}
