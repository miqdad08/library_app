import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../injection_container.dart';
import '../../../borrowing/presentation/bloc/borrowing_bloc.dart';
import '../bloc/book_bloc.dart';
import '../../domain/entities/book_entity.dart';

class BookDetailScreen extends StatelessWidget {
  final String bookId;

  const BookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BookBloc>()..add(FetchBookDetail(bookId: bookId)),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: BlocListener<BorrowingBloc, BorrowingState>(
          listener: (context, borrowingState) {
            if (borrowingState is CreateBorrowingSuccess) {
              // Sesuaikan dengan nama state sukses di BorrowingBloc kamu
              _showSuccessDialog(context, () {
                context.read<BookBloc>().add(FetchBookDetail(bookId: bookId));
              });
            } else if (borrowingState is BorrowingError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(borrowingState.message)));
            }
          },
          child: BlocBuilder<BookBloc, BookState>(
            builder: (context, state) {
              if (state is BookLoading) {
                return _buildLoadingState();
              }
              if (state is BookDetailLoaded) {
                return _buildDetailContent(context, state.book);
              }
              if (state is BookError) {
                return _buildErrorState(context, state.message);
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDetailContent(BuildContext context, BookEntity book) {
    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(context, book),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitle(book),
                const SizedBox(height: 16),
                _buildInfoChips(book),
                const SizedBox(height: 20),
                _buildInfoGrid(book),
                const SizedBox(height: 20),
                _buildDescription(book),
                const SizedBox(height: 28),
                _buildBorrowButton(context, book),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSliverAppBar(BuildContext context, BookEntity book) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(background: _buildCoverHero(book)),
    );
  }

  Widget _buildCoverHero(BookEntity book) {
    if (book.gambarBuku == null || book.gambarBuku!.isEmpty) {
      return Container(
        color: AppColors.primary,
        child: const Center(
          child: Icon(Icons.menu_book_rounded, color: Colors.white38, size: 80),
        ),
      );
    }
    return CachedNetworkImage(
      imageUrl: book.gambarBuku!,
      fit: BoxFit.cover,
      placeholder: (_, __) => Shimmer.fromColors(
        baseColor: AppColors.shimmerBase,
        highlightColor: AppColors.shimmerHighlight,
        child: Container(color: Colors.white),
      ),
      errorWidget: (_, __, ___) => Container(
        color: AppColors.primary,
        child: const Center(
          child: Icon(Icons.menu_book_rounded, color: Colors.white38, size: 80),
        ),
      ),
    );
  }

  Widget _buildTitle(BookEntity book) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(book.judulBuku, style: AppTextStyles.headline2),
        const SizedBox(height: 6),
        Text('Tahun Terbit: ${book.tahunTerbit}', style: AppTextStyles.body2),
      ],
    );
  }

  Widget _buildInfoChips(BookEntity book) {
    return Row(
      children: [
        _InfoChip(
          icon: Icons.inventory_2_outlined,
          label: book.isAvailable ? 'Stok: ${book.stokBuku}' : 'Stok Habis',
          color: book.isAvailable ? AppColors.success : AppColors.error,
        ),
        const SizedBox(width: 8),
        _InfoChip(
          icon: Icons.shelves,
          label: 'Rak: ${book.rakBuku}',
          color: AppColors.primaryLight,
        ),
      ],
    );
  }

  Widget _buildInfoGrid(BookEntity book) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          _InfoRow(label: 'ISBN', value: book.isbn),
          const Divider(color: AppColors.divider, height: 24),
          _InfoRow(label: 'Letak Rak', value: book.rakBuku),
          const Divider(color: AppColors.divider, height: 24),
          _InfoRow(label: 'Stok Tersedia', value: '${book.stokBuku} eksemplar'),
          const Divider(color: AppColors.divider, height: 24),
          _InfoRow(label: 'Tahun Terbit', value: '${book.tahunTerbit}'),
        ],
      ),
    );
  }

  Widget _buildDescription(BookEntity book) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Deskripsi Buku', style: AppTextStyles.headline3),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Text(
            book.deskrpsiBuku.isNotEmpty
                ? book.deskrpsiBuku
                : 'Tidak ada deskripsi tersedia untuk buku ini.',
            style: AppTextStyles.body1,
          ),
        ),
      ],
    );
  }

  Widget _buildBorrowButton(BuildContext context, BookEntity book) {
    return BlocBuilder<BorrowingBloc, BorrowingState>(
      builder: (context, state) {
        final isLoading = state is BorrowingLoading;
        return ElevatedButton(
          onPressed: book.isAvailable && !isLoading
              ? () => _openBorrowSheet(context, book)
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: book.isAvailable
                ? AppColors.accent
                : AppColors.textHint,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.textHint,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: AppTextStyles.button,
          ),
          child: isLoading
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.bookmark_add_outlined, size: 20),
                    const SizedBox(width: 8),
                    Text(book.isAvailable ? 'Pinjam Buku' : 'Stok Habis'),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _openBorrowSheet(BuildContext context, BookEntity book) async {
    context.read<BorrowingBloc>().add(
      SubmitBorrowing(
        ///Saya hardcoded karena belum ada fitur daftar anggota, jadi saya asumsikan user yang sedang login adalah anggota dengan ID "ANGGOTA_01"
        memberId: 'ANGGOTA_01',
        borrowDate: DateTime.now(),

        ///Saya set default durasi peminjaman 7 hari
        dueDate: DateTime.now().add(const Duration(days: 7)),
        collateral: 'KTP',
        bookIds: [book.idBuku],
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, Function()? onDialogClosed) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Borrowing Confirmed!',
                style: AppTextStyles.headline3,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Buku ini telah berhasil dipinjam. Pastikan untuk mengembalikan tepat waktu ya!',
                style: AppTextStyles.body2,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Great, Got It!',
                    style: AppTextStyles.button,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((_) {
      if (onDialogClosed != null) onDialogClosed();
    });
  }

  Widget _buildLoadingState() {
    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.primary),
      body: Shimmer.fromColors(
        baseColor: AppColors.shimmerBase,
        highlightColor: AppColors.shimmerHighlight,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(height: 300, color: Colors.white),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 24,
                      width: double.infinity,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 10),
                    Container(height: 16, width: 160, color: Colors.white),
                    const SizedBox(height: 20),
                    Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.error,
                size: 56,
              ),
              const SizedBox(height: 16),
              const Text('Gagal Memuat Detail', style: AppTextStyles.headline3),
              const SizedBox(height: 8),
              Text(
                message,
                style: AppTextStyles.body2,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.read<BookBloc>().add(
                  FetchBookDetail(bookId: bookId),
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 120, child: Text(label, style: AppTextStyles.label)),
        const Text(' : ', style: AppTextStyles.label),
        Expanded(child: Text(value, style: AppTextStyles.body2)),
      ],
    );
  }
}
