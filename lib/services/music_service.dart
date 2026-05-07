import '../models/song.dart';

class MusicService {
  // Danh sách bài hát với URL mp3 public, miễn phí
  static List<Song> getPublicSongs() {
    return [
      Song(
        id: '1',
        title: 'Đi Đu Đưa Đi',
        artist: 'Bích Phương',
        thumbnailUrl:
            'https://res.cloudinary.com/duzs5rkdn/image/upload/v1778159893/1_dx7isy.jpg',
        audioUrl:
            'https://imedia.imuzik.com.vn/media2/ringbacktones/601/852/0/0000/0009/911.mp3',
      ),
      Song(
        id: '2',
        title: 'Viết Tiếp Câu Chuyện Hòa Bình (Remix)',
        artist: 'Nguyễn Duyên Quỳnh',
        thumbnailUrl:
            'https://res.cloudinary.com/duzs5rkdn/image/upload/v1778159893/2_vfcmlf.jpg',
        audioUrl:
            'https://imedia.imuzik.com.vn/media2/ringbacktones/601/546/0/0000/0009/239.mp3',
      ),
      Song(
        id: '3',
        title: 'Phải thế thôi',
        artist: 'Lê Bảo Bình',
        thumbnailUrl:
            'https://res.cloudinary.com/duzs5rkdn/image/upload/v1778159893/3_mno9nh.jpg',
        audioUrl:
            'http://imedia.imuzik.com.vn/media2/ringbacktones/601/986/0/0000/0000/580.mp3',
      ),
      Song(
        id: '4',
        title: 'Hoa va Vay (Rock ver.)',
        artist: 'Quốc Thiên',
        thumbnailUrl:
            'https://res.cloudinary.com/duzs5rkdn/image/upload/v1778159893/4_uiho9e.jpg',
        audioUrl:
            'http://imedia.imuzik.com.vn/media2/ringbacktones/601/600/0/0000/0000/698.mp3',
      ),
      Song(
        id: '5',
        title: 'Mơ Một Giấc Mơ',
        artist: 'Nguyễn Đình Vũ, Tăng Phúc',
        thumbnailUrl:
            'https://res.cloudinary.com/duzs5rkdn/image/upload/v1778159893/5_jknitl.jpg',
        audioUrl:
            'http://imedia.imuzik.com.vn/media2/ringbacktones/601/591/0/0000/0005/477.mp3',
      ),
      Song(
        id: '6',
        title: 'Mãi yêu mình em',
        artist: 'Lân Nhã',
        thumbnailUrl:
            'https://res.cloudinary.com/duzs5rkdn/image/upload/v1778159893/6_a6isz1.jpg',
        audioUrl:
            'http://imedia.imuzik.com.vn/media2/ringbacktones/601/591/0/0000/0007/188.mp3',
      ),
      Song(
        id: '7',
        title: 'Éo le cuộc tình',
        artist: 'Dương Ngọc Thái',
        thumbnailUrl:
            'https://res.cloudinary.com/duzs5rkdn/image/upload/v1778159894/7_pjgryj.jpg',
        audioUrl:
            'http://imedia.imuzik.com.vn/media2/ringbacktones/601/604/0/0000/0001/549.mp3',
      ),
      Song(
        id: '8',
        title: 'Bay Giữa Ngân Hà',
        artist: 'Nam Cường',
        thumbnailUrl:
            'https://res.cloudinary.com/duzs5rkdn/image/upload/v1778159893/8_kocpgq.jpg',
        audioUrl:
            'http://imedia.imuzik.com.vn/media2/ringbacktones/601/613/0/0000/0001/997.mp3',
      ),
    ];
  }

  static List<Song> searchSongs(List<Song> songs, String query) {
    if (query.isEmpty) return songs;
    final q = query.toLowerCase();
    return songs
        .where(
          (s) =>
              s.title.toLowerCase().contains(q) ||
              s.artist.toLowerCase().contains(q),
        )
        .toList();
  }
}
