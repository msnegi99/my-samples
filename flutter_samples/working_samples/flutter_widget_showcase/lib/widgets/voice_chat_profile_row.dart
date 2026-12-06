import 'package:flutter/material.dart';

class VoiceChatProfileRow extends StatelessWidget {
  final String imageUrl;
  final String username;
  final Color usernameColor;
  final bool isInVoice;
  final bool isStreaming;
  final VoidCallback? onTap;

  static const Color _backgroundColor = Color(0xFF1E1E1E);
  static const Color _voiceStatusColor = Color(0xFF43B581);
  static const Color _streamStatusColor = Color(0xFFF47B45);

  const VoiceChatProfileRow({
    super.key,
    required this.imageUrl,
    required this.username,
    this.usernameColor = const Color(0xFF4AAFF8),
    this.isInVoice = true,
    this.isStreaming = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: _backgroundColor,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildAvatarWithStatus(),

            const SizedBox(width: 12.0),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: usernameColor,
                      fontSize: 16.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  if (isInVoice)
                    Row(
                      children: [
                        Icon(
                          Icons.volume_up,
                          color: _voiceStatusColor,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'In voice',
                          style: TextStyle(
                            color: _voiceStatusColor,
                            fontSize: 14.0,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarWithStatus() {
    const double avatarSize = 48.0;
    const double statusIconSize = 16.0;

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(avatarSize / 2),
          child: Image.network(
            imageUrl,
            width: avatarSize,
            height: avatarSize,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: avatarSize,
              height: avatarSize,
              color: Colors.grey.shade700,
              child: const Icon(Icons.person, color: Colors.white70),
            ),
          ),
        ),

        if (isStreaming)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: statusIconSize,
              height: statusIconSize,
              decoration: BoxDecoration(
                color: _streamStatusColor,
                shape: BoxShape.circle,
                border: Border.all(color: _backgroundColor, width: 2),
              ),
              child: const Icon(
                Icons.visibility,
                color: Colors.white,
                size: 10,
              ),
            ),
          ),
      ],
    );
  }
}
