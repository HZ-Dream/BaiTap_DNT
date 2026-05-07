import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';
import '../services/music_service.dart';

enum RepeatMode { none, one, all }

class MusicProvider extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  List<Song> _allSongs = [];
  List<Song> _playlist = [];
  List<Song> _searchResults = [];
  String _searchQuery = '';
  
  Song? _currentSong;
  int _currentIndex = -1;
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  RepeatMode _repeatMode = RepeatMode.none;
  bool _isShuffle = false;

  // Getters
  List<Song> get allSongs => _allSongs;
  List<Song> get displaySongs => _searchQuery.isEmpty ? _allSongs : _searchResults;
  Song? get currentSong => _currentSong;
  int get currentIndex => _currentIndex;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  Duration get position => _position;
  Duration get duration => _duration;
  RepeatMode get repeatMode => _repeatMode;
  bool get isShuffle => _isShuffle;
  AudioPlayer get audioPlayer => _audioPlayer;

  MusicProvider() {
    _loadSongs();
    _setupListeners();
  }

  void _loadSongs() {
    _allSongs = MusicService.getPublicSongs();
    _playlist = List.from(_allSongs);
    notifyListeners();
  }

  void _setupListeners() {
    _audioPlayer.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });

    _audioPlayer.durationStream.listen((dur) {
      if (dur != null) _duration = dur;
      notifyListeners();
    });

    _audioPlayer.playingStream.listen((playing) {
      _isPlaying = playing;
      notifyListeners();
    });

    _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _onSongCompleted();
      }
    });
  }

  void _onSongCompleted() {
    switch (_repeatMode) {
      case RepeatMode.one:
        seek(Duration.zero);
        play();
        break;
      case RepeatMode.all:
        playNext();
        break;
      case RepeatMode.none:
        if (_currentIndex < _playlist.length - 1) {
          playNext();
        }
        break;
    }
  }

  Future<void> playSong(Song song) async {
    _currentSong = song;
    _currentIndex = _playlist.indexWhere((s) => s.id == song.id);
    _isLoading = true;
    notifyListeners();

    try {
      await _audioPlayer.setUrl(song.audioUrl);
      await _audioPlayer.play();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Error playing song: $e');
    }
  }

  Future<void> play() async {
    await _audioPlayer.play();
  }

  Future<void> pause() async {
    await _audioPlayer.pause();
  }

  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> playNext() async {
    if (_playlist.isEmpty) return;
    int nextIndex;
    if (_isShuffle) {
      nextIndex = (DateTime.now().millisecondsSinceEpoch % _playlist.length).toInt();
    } else {
      nextIndex = (_currentIndex + 1) % _playlist.length;
    }
    await playSong(_playlist[nextIndex]);
  }

  Future<void> playPrevious() async {
    if (_playlist.isEmpty) return;
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    int prevIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
    await playSong(_playlist[prevIndex]);
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  void toggleRepeat() {
    switch (_repeatMode) {
      case RepeatMode.none:
        _repeatMode = RepeatMode.all;
        break;
      case RepeatMode.all:
        _repeatMode = RepeatMode.one;
        break;
      case RepeatMode.one:
        _repeatMode = RepeatMode.none;
        break;
    }
    notifyListeners();
  }

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    _searchResults = MusicService.searchSongs(_allSongs, query);
    notifyListeners();
  }

  void updateLikedStatus(List<String> likedIds) {
    for (var song in _allSongs) {
      song.isLiked = likedIds.contains(song.id);
    }
    notifyListeners();
  }

  String formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
