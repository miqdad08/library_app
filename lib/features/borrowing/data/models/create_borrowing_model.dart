
import '../../domain/entities/create_borrowing_entity.dart';

/// Request payload — serialised to JSON and sent to the API.
class CreateBorrowingRequestModel {
  final String memberId;
  final DateTime borrowDate;
  final DateTime dueDate;
  final String collateral;
  final List<Map<String, String>> details;

  CreateBorrowingRequestModel({
    required this.memberId,
    required this.borrowDate,
    required this.dueDate,
    required this.collateral,
    required this.details,
  });

  factory CreateBorrowingRequestModel.fromEntity(
      CreateBorrowingEntity entity) {
    return CreateBorrowingRequestModel(
      memberId: entity.memberId,
      borrowDate: entity.borrowDate,
      dueDate: entity.dueDate,
      collateral: entity.collateral,
      details: entity.details
          .map((d) => {'id_buku': d.bookId})
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id_anggota': memberId,
        'tgl_pinjam': borrowDate.toUtc().toIso8601String(),
        'tgl_hrs_kembali': dueDate.toUtc().toIso8601String(),
        'jaminan': collateral,
        'details': details,
      };
}

/// Response payload — deserialised from the API response.
class CreatedBorrowingModel extends CreatedBorrowingEntity {
  const CreatedBorrowingModel({
    required super.id,
    required super.memberId,
    required super.borrowDate,
    required super.dueDate,
    required super.collateral,
    required super.status,
    required super.bookIds,
  });

  factory CreatedBorrowingModel.fromJson(Map<String, dynamic> json) {
    // Unwrap a possible "data" envelope.
    final Map<String, dynamic> data =
        json.containsKey('data') && json['data'] is Map<String, dynamic>
            ? json['data'] as Map<String, dynamic>
            : json;

    // Parse details array to extract book IDs.
    final rawDetails = data['details'] as List<dynamic>? ?? [];
    final bookIds = rawDetails
        .map((d) =>
            (d as Map<String, dynamic>)['id_buku'] as String? ?? '')
        .where((id) => id.isNotEmpty)
        .toList();

    return CreatedBorrowingModel(
      id: data['id_peminjaman'] as String? ??
          data['id'] as String? ??
          '',
      memberId: data['id_anggota'] as String? ?? '',
      borrowDate: _parseDate(data['tgl_pinjam']),
      dueDate: _parseDate(data['tgl_hrs_kembali']),
      collateral: data['jaminan'] as String? ?? '',
      status: data['status'] as String? ?? '',
      bookIds: bookIds,
    );
  }

  CreatedBorrowingEntity toEntity() => CreatedBorrowingEntity(
        id: id,
        memberId: memberId,
        borrowDate: borrowDate,
        dueDate: dueDate,
        collateral: collateral,
        status: status,
        bookIds: bookIds,
      );

  static DateTime _parseDate(dynamic v) {
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    return DateTime.now();
  }
}
