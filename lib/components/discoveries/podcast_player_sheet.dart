import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../models/podcast_model.dart';
import '../../services/feedback_service.dart';
import '../common/heritage_photo.dart';

/// Interactive audio player sheet for bundled MP3s and cloud audio URLs.
class PodcastPlayerSheet extends StatefulWidget {
  const PodcastPlayerSheet({
    super.key,
    required this.episode,
    required this.locationName,
    required this.locationImageUrl,
  });

  final PodcastEpisodeModel episode;
  final String locationName;
  final String locationImageUrl;

  static void show(
    BuildContext context, {
    required PodcastEpisodeModel episode,
    required String locationName,
    required String locationImageUrl,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => PodcastPlayerSheet(
      episode: episode,
      locationName: locationName,
      locationImageUrl: locationImageUrl,
    ),
  );

  @override
  State<PodcastPlayerSheet> createState() => _PodcastPlayerSheetState();
}

class _PodcastPlayerSheetState extends State<PodcastPlayerSheet> {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;

  PlayerState _playerState = PlayerState.stopped;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _playbackRate = 1.0;
  bool _isLoading = false;
  String? _error;

  bool get _hasAudio =>
      widget.episode.audioUrl != null && widget.episode.audioUrl!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_hasAudio) {
      _initAudio();
    }
  }

  Future<void> _initAudio() async {
    final player = AudioPlayer();
    _player = player;

    _stateSub = player.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() => _playerState = state);
    });
    _posSub = player.onPositionChanged.listen((pos) {
      if (!mounted) return;
      setState(() => _position = pos);
    });
    _durSub = player.onDurationChanged.listen((dur) {
      if (!mounted) return;
      setState(() => _duration = dur);
    });

    await _startPlayback();
  }

  Future<void> _startPlayback() async {
    final url = widget.episode.audioUrl;
    final player = _player;
    if (url == null || url.isEmpty || player == null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final Source source = url.startsWith('http')
          ? UrlSource(url)
          : AssetSource(
              url.startsWith('assets/') ? url.substring('assets/'.length) : url,
            );
      await player.play(source);
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Could not play audio file.');
      }
      debugPrint('Podcast playback error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _togglePlayPause() async {
    final player = _player;
    if (player == null) return;
    FeedbackService.buttonClick();

    if (_playerState == PlayerState.playing) {
      await player.pause();
    } else if (_playerState == PlayerState.paused) {
      await player.resume();
    } else {
      await _startPlayback();
    }
  }

  Future<void> _seekBy(Duration offset) async {
    final player = _player;
    if (player == null) return;
    FeedbackService.selectionPulse();
    final target = _position + offset;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (_duration > Duration.zero && target > _duration
              ? _duration
              : target);
    await player.seek(clamped);
  }

  Future<void> _cycleSpeed() async {
    final player = _player;
    if (player == null) return;
    FeedbackService.selectionPulse();
    const speeds = [1.0, 1.25, 1.5, 2.0];
    final nextIdx = (speeds.indexOf(_playbackRate) + 1) % speeds.length;
    final nextSpeed = speeds[nextIdx];
    await player.setPlaybackRate(nextSpeed);
    if (mounted) setState(() => _playbackRate = nextSpeed);
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) {
      return '${d.inHours}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _player?.stop();
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final episode = widget.episode;
    final maxSeconds =
        _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : 1.0;
    final currentSeconds = _position.inSeconds
        .toDouble()
        .clamp(0.0, maxSeconds);
    final isPlaying = _playerState == PlayerState.playing;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: HeritagePhoto(
                url: widget.locationImageUrl,
                label: widget.locationName,
                height: 160,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              episode.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (episode.subtitle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                episode.subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 16),

            if (!_hasAudio) ...[
              const Text('Audio playback is not available yet.'),
            ] else ...[
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: AppColors.error, fontSize: 13),
                  ),
                ),

              // Scrubber & Timestamps
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.primary,
                  inactiveTrackColor: AppColors.surfaceElevated,
                  thumbColor: AppColors.primary,
                ),
                child: Slider(
                  value: currentSeconds,
                  max: maxSeconds,
                  onChanged: _duration.inSeconds > 0
                      ? (val) {
                          _player?.seek(Duration(seconds: val.round()));
                        }
                      : null,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(_position),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      _duration > Duration.zero
                          ? _formatDuration(_duration)
                          : '--:--',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Playback Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: _cycleSpeed,
                    child: Text(
                      '${_playbackRate}x',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Back 10 seconds',
                    icon: const Icon(Icons.replay_10_rounded, size: 30),
                    color: AppColors.textPrimary,
                    onPressed: () => _seekBy(const Duration(seconds: -10)),
                  ),
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: _isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : IconButton(
                            tooltip: isPlaying ? 'Pause' : 'Play',
                            icon: Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 34,
                            ),
                            onPressed: _togglePlayPause,
                          ),
                  ),
                  IconButton(
                    tooltip: 'Forward 10 seconds',
                    icon: const Icon(Icons.forward_10_rounded, size: 30),
                    color: AppColors.textPrimary,
                    onPressed: () => _seekBy(const Duration(seconds: 10)),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ],

            if (episode.highlights.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Episode Notes',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),
              ...episode.highlights.map(
                (text) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '• ',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          text,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
