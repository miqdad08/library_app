import '../../domain/entities/book_entity.dart';

class BookModel extends BookEntity {
  const BookModel({
    required super.idBuku,
    required super.isbn,
    required super.idKategoriBuku,
    required super.judulBuku,
    required super.tahunTerbit,
    required super.stokBuku,
    required super.rakBuku,
    required super.deskrpsiBuku,
    super.gambarBuku,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      idBuku: json['id_buku'] ?? "",
      isbn: json['isbn'] as String? ?? '',
      idKategoriBuku: _parseInt(json['id_kategori_buku']),
      judulBuku: json['judul_buku'] as String? ?? '',
      tahunTerbit: _parseInt(json['tahun_terbit']),
      stokBuku: _parseInt(json['stok_buku']),
      rakBuku: json['rak_buku'] as String? ?? '',
      deskrpsiBuku: json['deskripsi_buku'] as String? ?? '',
      gambarBuku: json['gambar_buku'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id_buku': idBuku,
        'isbn': isbn,
        'id_kategori_buku': idKategoriBuku,
        'judul_buku': judulBuku,
        'tahun_terbit': tahunTerbit,
        'stok_buku': stokBuku,
        'rak_buku': rakBuku,
        'deskripsi_buku': deskrpsiBuku,
        'gambar_buku': gambarBuku,
      };

  BookEntity toEntity() => BookEntity(
        idBuku: idBuku,
        isbn: isbn,
        idKategoriBuku: idKategoriBuku,
        judulBuku: judulBuku,
        tahunTerbit: tahunTerbit,
        stokBuku: stokBuku,
        rakBuku: rakBuku,
        deskrpsiBuku: deskrpsiBuku,
        gambarBuku: gambarBuku,
      );

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
