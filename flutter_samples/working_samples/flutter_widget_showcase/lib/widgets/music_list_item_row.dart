import 'package:flutter/material.dart';

class MusicListItemRow extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String artist;
  final bool isPlaying;
  final VoidCallback onTap;
  final IconData trailingIcon;

  const MusicListItemRow({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.artist,
    required this.onTap,
    this.isPlaying = false,
    this.trailingIcon = Icons.more_vert,
  });

  @override
  Widget build(BuildContext context) {
    final Color titleColor = isPlaying ? Colors.green.shade400 : Colors.white;
    final Color subtitleColor = isPlaying
        ? Colors.green.shade400
        : Colors.grey.shade400;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Image.network(
                imageUrl,
                width: 56.0,
                height: 56.0,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 56.0,
                  height: 56.0,
                  color: Colors.grey.shade800,
                  child: const Icon(Icons.music_note, color: Colors.white70),
                ),
              ),
            ),

            const SizedBox(width: 12.0),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 16.0,
                      fontWeight: isPlaying
                          ? FontWeight.bold
                          : FontWeight.normal,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    artist,
                    style: TextStyle(
                      color: subtitleColor,
                      fontSize: 14.0,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8.0),

            Row(
              children: [
                if (isPlaying)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Icon(
                      Icons.volume_up,
                      color: Colors.green.shade400,
                      size: 20.0,
                    ),
                  ),

                Icon(trailingIcon, color: Colors.white54, size: 24.0),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
