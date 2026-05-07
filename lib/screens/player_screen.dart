import 'dart:math' as math;
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/app_theme.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<MusicProvider, AuthProvider>(
      builder: (context, musicProvider, authProvider, _) {
        final song = musicProvider.currentSong;
        if (song == null) {
          return const Scaffold(
            body: Center(
              child: Text(
                'Không có bài hát',
                style: TextStyle(color: AppTheme.textPrimary),
              ),
            ),
          );
        }

        // Sync rotation with play state
        if (musicProvider.isPlaying) {
          _rotationController.forward();
        } else {
          _rotationController.stop();
        }

        final progress = musicProvider.duration.inMilliseconds > 0
            ? musicProvider.position.inMilliseconds /
                  musicProvider.duration.inMilliseconds
            : 0.0;

        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            leading: IconButton(
              icon: const Icon(Icons.keyboard_arrow_down, size: 32),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Đang phát',
              style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
            ),
            centerTitle: true,
            actions: [
              IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Album Art with rotation
                Expanded(
                  flex: 5,
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _rotationController,
                      builder: (_, child) {
                        return Transform.rotate(
                          angle: musicProvider.isPlaying
                              ? _rotationController.value * 2 * math.pi
                              : _rotationController.value * 2 * math.pi,
                          child: child,
                        );
                      },
                      child: Container(
                        width: 260,
                        height: 260,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withOpacity(0.4),
                              blurRadius: 40,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.network(
                            song.thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: AppTheme.cardColor,
                              child: const Icon(
                                Icons.music_note,
                                color: AppTheme.primary,
                                size: 80,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Song info + like button
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.title,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            song.artist,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (authProvider.isLoggedIn)
                      IconButton(
                        onPressed: () {
                          authProvider.toggleLike(song.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                authProvider.isLiked(song.id)
                                    ? '❤️ Đã thêm vào yêu thích'
                                    : '💔 Đã xóa khỏi yêu thích',
                              ),
                              duration: const Duration(seconds: 1),
                              backgroundColor: AppTheme.surfaceLight,
                            ),
                          );
                        },
                        icon: Icon(
                          authProvider.isLiked(song.id)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: authProvider.isLiked(song.id)
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                          size: 28,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                // Progress bar
                Column(
                  children: [
                    Slider(
                      value: progress.clamp(0.0, 1.0),
                      onChanged: (value) {
                        final position = Duration(
                          milliseconds:
                              (value * musicProvider.duration.inMilliseconds)
                                  .round(),
                        );
                        musicProvider.seek(position);
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            musicProvider.formatDuration(
                              musicProvider.position,
                            ),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            musicProvider.formatDuration(
                              musicProvider.duration,
                            ),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Controls row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Shuffle
                    IconButton(
                      onPressed: musicProvider.toggleShuffle,
                      icon: Icon(
                        Icons.shuffle,
                        color: musicProvider.isShuffle
                            ? AppTheme.primary
                            : AppTheme.textSecondary,
                        size: 22,
                      ),
                    ),
                    // Previous
                    IconButton(
                      onPressed: musicProvider.playPrevious,
                      icon: const Icon(
                        Icons.skip_previous,
                        color: AppTheme.textPrimary,
                        size: 36,
                      ),
                    ),
                    // Play/Pause main button
                    GestureDetector(
                      onTap: musicProvider.togglePlayPause,
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: const BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x661DB954),
                              blurRadius: 20,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: musicProvider.isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.black,
                                strokeWidth: 2,
                              )
                            : Icon(
                                musicProvider.isPlaying
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                color: Colors.black,
                                size: 36,
                              ),
                      ),
                    ),
                    // Next
                    IconButton(
                      onPressed: musicProvider.playNext,
                      icon: const Icon(
                        Icons.skip_next,
                        color: AppTheme.textPrimary,
                        size: 36,
                      ),
                    ),
                    // Repeat
                    IconButton(
                      onPressed: musicProvider.toggleRepeat,
                      icon: Icon(
                        musicProvider.repeatMode == RepeatMode.one
                            ? Icons.repeat_one
                            : Icons.repeat,
                        color: musicProvider.repeatMode != RepeatMode.none
                            ? AppTheme.primary
                            : AppTheme.textSecondary,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}
