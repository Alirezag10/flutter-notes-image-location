class Note {
  const Note({
    this.id,
    required this.title,
    required this.body,
    this.imagePath,
    this.lat,
    this.lng,
  });
  final int? id;
  final String title;
  final String body;
  final String? imagePath;
  final double? lat;
  final double? lng;
  bool get hasLocation => lat != null && lng != null;
  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'body': body,
    'imagePath': imagePath,
    'lat': lat,
    'lng': lng,
  };
  factory Note.fromMap(Map<String, Object?> map) => Note(
    id: map['id'] as int?,
    title: map['title'] as String? ?? '',
    body: map['body'] as String? ?? '',
    imagePath: map['imagePath'] as String?,
    lat: (map['lat'] as num?)?.toDouble(),
    lng: (map['lng'] as num?)?.toDouble(),
  );
  static const _unset = Object();
  Note copyWith({
    int? id,
    String? title,
    String? body,
    Object? imagePath = _unset,
    Object? lat = _unset,
    Object? lng = _unset,
  }) => Note(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    imagePath: identical(imagePath, _unset)
        ? this.imagePath
        : imagePath as String?,
    lat: identical(lat, _unset) ? this.lat : lat as double?,
    lng: identical(lng, _unset) ? this.lng : lng as double?,
  );
}
