import 'package:equatable/equatable.dart';

class BookEntity extends Equatable {
  final String idBuku;
  final String isbn;
  final int idKategoriBuku;
  final String judulBuku;
  final int tahunTerbit;
  final int stokBuku;
  final String rakBuku;
  final String deskrpsiBuku;
  final String? gambarBuku;

  const BookEntity({
    required this.idBuku,
    required this.isbn,
    required this.idKategoriBuku,
    required this.judulBuku,
    required this.tahunTerbit,
    required this.stokBuku,
    required this.rakBuku,
    required this.deskrpsiBuku,
    this.gambarBuku,
  });

  bool get isAvailable => stokBuku > 0;

  @override
  List<Object?> get props => [
        idBuku,
        isbn,
        idKategoriBuku,
        judulBuku,
        tahunTerbit,
        stokBuku,
        rakBuku,
        deskrpsiBuku,
        gambarBuku,
      ];
}
