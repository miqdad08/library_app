import 'package:equatable/equatable.dart';

class BorrowingEntity extends Equatable {
  final int idPeminjaman;
  final String namaAnggota;
  final String judulBuku;
  final DateTime tglPinjam;
  final DateTime tglHrsKembali;
  final DateTime? tglKembali;
  final String status;

  const BorrowingEntity({
    required this.idPeminjaman,
    required this.namaAnggota,
    required this.judulBuku,
    required this.tglPinjam,
    required this.tglHrsKembali,
    this.tglKembali,
    required this.status,
  });

  bool get isTerlambat {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final batas = DateTime(
      tglHrsKembali.year,
      tglHrsKembali.month,
      tglHrsKembali.day,
    );
    // Sudah terlambat jika belum dikembalikan DAN batas sudah lewat
    return tglKembali == null && today.isAfter(batas);
  }

  bool get isSudahKembali => tglKembali != null;

  @override
  List<Object?> get props => [
        idPeminjaman,
        namaAnggota,
        judulBuku,
        tglPinjam,
        tglHrsKembali,
        tglKembali,
        status,
      ];
}
