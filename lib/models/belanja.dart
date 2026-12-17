class Belanja {
  final int? id;
  final String nama;
  final bool sudahDibeli;
  final String? fotoPath;
  final double? lat;
  final double? lng;

  Belanja({
    this.id,
    required this.nama,
    this.sudahDibeli = false,
    this.fotoPath,
    this.lat,
    this.lng,
  });

  // Dari JSON API (/todos)
  factory Belanja.fromJson(Map<String, dynamic> json) => Belanja(
        id: json['id'] as int?,
        nama: json['title'] as String,
        sudahDibeli: json['completed'] as bool,
      );

  // Ke JSON API
  Map<String, dynamic> toJson() => {
        'userId': 1,
        'title': nama,
        'completed': sudahDibeli,
      };

  // Dari baris SQLite
  factory Belanja.fromMap(Map<String, dynamic> m) => Belanja(
        id: m['id'] as int?,
        nama: m['nama'] as String,
        sudahDibeli: (m['sudahDibeli'] as int) == 1,
        fotoPath: m['fotoPath'] as String?,
        lat: (m['lat'] as num?)?.toDouble(),
        lng: (m['lng'] as num?)?.toDouble(),
      );

  // Ke baris SQLite (bool disimpan 0/1)
  Map<String, dynamic> toMap() => {
        'id': id,
        'nama': nama,
        'sudahDibeli': sudahDibeli ? 1 : 0,
        'fotoPath': fotoPath,
        'lat': lat,
        'lng': lng,
      };

  Belanja copyWith({bool? sudahDibeli}) => Belanja(
        id: id,
        nama: nama,
        sudahDibeli: sudahDibeli ?? this.sudahDibeli,
        fotoPath: fotoPath,
        lat: lat,
        lng: lng,
      );
}
