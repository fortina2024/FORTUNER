import 'package:flutter/material.dart';
import 'dart:math';

class VisualizerBars extends StatefulWidget {
  final bool isPlaying;
  final Color barColor; // couleur personnalisable

  const VisualizerBars({super.key, required this.isPlaying, this.barColor = Colors.green});

  @override
  State<VisualizerBars> createState() => _VisualizerBarsState();
}

class _VisualizerBarsState extends State<VisualizerBars>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _rnd = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isPlaying) return const Icon(Icons.music_note, size: 30, color: Colors.grey);

    return SizedBox(
      height: 50, // hauteur du graphique
      width: double.infinity, // occupe toute la largeur
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          final barCount = (MediaQuery.of(context).size.width ~/ 10); // nombre de barres selon largeur
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(barCount, (i) {
              final h = 5 + _rnd.nextInt(25);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Container(
                    height: h.toDouble(),
                    color: widget.barColor,
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
