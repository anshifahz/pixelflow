class Photo {
  final String id;
  final String author;
  final int width;
  final int height;
  final String url;
  final String downloadUrl;

  Photo({
    required this.id,
    required this.author,
    required this.width,
    required this.height,
    required this.url,
    required this.downloadUrl,
  });

  factory Photo.fromJson(Map<String, dynamic> json) {
    return Photo(
      id: json['id'] as String? ?? '',
      author: json['author'] as String? ?? 'Unknown Author',
      width: json['width'] is int ? json['width'] as int : int.parse(json['width'].toString()),
      height: json['height'] is int ? json['height'] as int : int.parse(json['height'].toString()),
      url: json['url'] as String? ?? '',
      downloadUrl: json['download_url'] as String? ?? '',
    );
  }


  String get thumbnailUrl => 'https://picsum.photos/id/$id/400/500';


  String get previewUrl => 'https://picsum.photos/id/$id/800/1000';


  double get aspect => width / height;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author': author,
      'width': width,
      'height': height,
      'url': url,
      'download_url': downloadUrl,
    };
  }
}
