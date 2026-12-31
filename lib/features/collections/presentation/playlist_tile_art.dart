import 'package:material_ui/material_ui.dart';
import 'package:ondule/app/theme/palette.dart';

class PlaylistTileArt extends StatelessWidget {
  const new({
    required this.seed,
    required this.size,
    this.icon = Icons.queue_music_rounded,
    super.key,
  });

  final int seed;
  final double size;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final hue = Palette.tileHues[seed.abs() % Palette.tileHues.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [hue, Color.lerp(hue, Colors.black, 0.4)!],
        ),
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.5),
    );
  }
}
