import '../../domain/entities/borrowing_entity.dart';

class BorrowingModel extends BorrowingEntity {
  const BorrowingModel({
    required super.idPeminjaman,
    required super.namaAnggota,
    required super.judulBuku,
    required super.tglPinjam,
    required super.tglHrsKembali,
    super.tglKembali,
    required super.status,
  });

  factory BorrowingModel.fromJson(Map<String, dynamic> json) {
    return BorrowingModel(
      idPeminjaman: _parseInt(json['id_peminjaman']),
      namaAnggota: json['nama_anggota'] as String? ??
          json['nama'] as String? ??
          json['anggota']?['nama'] as String? ??
          'Tidak Diketahui',
      judulBuku: json['judul_buku'] as String? ??
          json['buku']?['judul_buku'] as String? ??
          'Tidak Diketahui',
      tglPinjam: _parseDate(json['tgl_pinjam']),
      tglHrsKembali: _parseDate(json['tgl_hrs_kembali']),
      tglKembali: json['tgl_kembali'] != null
          ? _parseDate(json['tgl_kembali'])
          : null,
      status: json['status'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id_peminjaman': idPeminjaman,
        'nama_anggota': namaAnggota,
        'judul_buku': judulBuku,
        'tgl_pinjam': tglPinjam.toIso8601String(),
        'tgl_hrs_kembali': tglHrsKembali.toIso8601String(),
        'tgl_kembali': tglKembali?.toIso8601String(),
        'status': status,
      };

  BorrowingEntity toEntity() => BorrowingEntity(
        idPeminjaman: idPeminjaman,
        namaAnggota: namaAnggota,
        judulBuku: judulBuku,
        tglPinjam: tglPinjam,
        tglHrsKembali: tglHrsKembali,
        tglKembali: tglKembali,
        status: status,
      );

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
