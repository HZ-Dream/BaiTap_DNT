class Song {
  final String id;
  final String title;
  final String artist;
  final String thumbnailUrl;
  final String audioUrl;
  final Duration duration;
  bool isLiked;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.thumbnailUrl,
    required this.audioUrl,
    this.duration = Duration.zero,
    this.isLiked = false,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Unknown Title',
      artist: json['artist'] ?? 'Unknown Artist',
      thumbnailUrl: json['thumbnailUrl'] ?? json['image'] ?? '',
      audioUrl: json['audioUrl'] ?? json['url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'thumbnailUrl': thumbnailUrl,
      'audioUrl': audioUrl,
      'isLiked': isLiked,
    };
  }

  Song copyWith({bool? isLiked}) {
    return Song(
      id: id,
      title: title,
      artist: artist,
      thumbnailUrl: thumbnailUrl,
      audioUrl: audioUrl,
      duration: duration,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}
