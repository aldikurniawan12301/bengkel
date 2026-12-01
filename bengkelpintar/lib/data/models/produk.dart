class Produk {
  const Produk({
    required this.id,
    required this.nama,
    required this.kategoriId,
    required this.kategoriNama,
    required this.harga,
    required this.stok,
    required this.stokMinimum,
    required this.aktif,
    this.fotoUrl,
  });

  final int id;
  final String nama;
  final int kategoriId;
  final String kategoriNama;
  final int harga;
  final int stok;
  final int stokMinimum;
  final bool aktif;
  final String? fotoUrl;

  factory Produk.fromJson(Map<String, dynamic> json) => Produk(
    id: (json['id'] as num).toInt(),
    nama: json['nama'] as String,
    kategoriId: (json['kategori_id'] as num).toInt(),
    kategoriNama: json['kategori_nama'] as String,
    harga: (json['harga'] as num).toInt(),
    stok: (json['stok'] as num).toInt(),
    stokMinimum: (json['stok_minimum'] as num).toInt(),
    aktif: json['aktif'] as bool,
    fotoUrl: json['foto_url'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'kategori_id': kategoriId,
    'kategori_nama': kategoriNama,
    'harga': harga,
    'stok': stok,
    'stok_minimum': stokMinimum,
    'aktif': aktif,
    if (fotoUrl != null) 'foto_url': fotoUrl,
  };

  Produk copyWith({
    int? id,
    String? nama,
    int? kategoriId,
    String? kategoriNama,
    int? harga,
    int? stok,
    int? stokMinimum,
    bool? aktif,
    String? fotoUrl,
    bool clearFotoUrl = false,
  }) => Produk(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    kategoriId: kategoriId ?? this.kategoriId,
    kategoriNama: kategoriNama ?? this.kategoriNama,
    harga: harga ?? this.harga,
    stok: stok ?? this.stok,
    stokMinimum: stokMinimum ?? this.stokMinimum,
    aktif: aktif ?? this.aktif,
    fotoUrl: clearFotoUrl ? null : (fotoUrl ?? this.fotoUrl),
  );
}
