import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/borrowing_entity.dart';
import '../bloc/borrowing_bloc.dart';

class BorrowingHistoryScreen extends StatelessWidget {
  const BorrowingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BorrowingBloc>()..add(const FetchAllBorrowing()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Riwayat Peminjaman'),
          backgroundColor: AppColors.primary,
          actions: [
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () =>
                    ctx.read<BorrowingBloc>().add(const FetchAllBorrowing()),
                tooltip: 'Refresh',
              ),
            ),
          ],
        ),
        body: BlocBuilder<BorrowingBloc, BorrowingState>(
          builder: (context, state) {
            if (state is BorrowingLoading) {
              return _buildShimmer();
            }
            if (state is BorrowingError) {
              return _buildErrorState(context, state);
            }
            if (state is BorrowingLoaded) {
              return _buildLoadedContent(context, state);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildLoadedContent(BuildContext context, BorrowingLoaded state) {
    if (state.peminjaman.isEmpty) {
      return _buildEmptyState();
    }
    return Column(
      children: [
        _buildSummaryBanner(state),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: state.peminjaman.length,
            itemBuilder: (context, index) => _BorrowingCard(
              peminjaman: state.peminjaman[index],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryBanner(BorrowingLoaded state) {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: _SummaryTile(
              count: state.peminjaman.length,
              label: 'Total',
              color: Colors.white,
            ),
          ),
          Container(width: 1, height: 36, color: Colors.white24),
          Expanded(
            child: _SummaryTile(
              count: state.totalAktif,
              label: 'Aktif',
              color: const Color(0xFF6EE7B7),
            ),
          ),
          Container(width: 1, height: 36, color: Colors.white24),
          Expanded(
            child: _SummaryTile(
              count: state.totalTerlambat,
              label: 'Terlambat',
              color: const Color(0xFFFCA5A5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (_, __) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 110,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, BorrowingError state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: (state.isUnauthorized ? AppColors.warning : AppColors.error)
                    .withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                state.isUnauthorized
                    ? Icons.lock_outline_rounded
                    : Icons.cloud_off_rounded,
                color: state.isUnauthorized ? AppColors.warning : AppColors.error,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              state.isUnauthorized ? 'Akses Ditolak' : 'Gagal Memuat Data',
              style: AppTextStyles.headline3,
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (!state.isUnauthorized)
              ElevatedButton.icon(
                onPressed: () => context
                    .read<BorrowingBloc>()
                    .add(const FetchAllBorrowing()),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(160, 44),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              )
            else
              ElevatedButton.icon(
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed('/login'),
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text('Login Kembali'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warning,
                  minimumSize: const Size(160, 44),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_rounded, color: AppColors.textHint, size: 64),
          SizedBox(height: 16),
          Text('Belum Ada Riwayat', style: AppTextStyles.headline3),
          SizedBox(height: 8),
          Text(
            'Tidak ada data peminjaman yang tersedia',
            style: AppTextStyles.body2,
          ),
        ],
      ),
    );
  }
}

class _BorrowingCard extends StatelessWidget {
  final BorrowingEntity peminjaman;

  const _BorrowingCard({required this.peminjaman});

  @override
  Widget build(BuildContext context) {
    final Color statusColor;
    final String statusLabel;
    final IconData statusIcon;

    if (peminjaman.isSudahKembali) {
      statusColor = AppColors.textSecondary;
      statusLabel = 'Dikembalikan';
      statusIcon = Icons.check_circle_outline_rounded;
    } else if (peminjaman.isTerlambat) {
      statusColor = AppColors.error;
      statusLabel = 'Terlambat';
      statusIcon = Icons.warning_amber_rounded;
    } else {
      statusColor = AppColors.success;
      statusLabel = 'Tepat Waktu';
      statusIcon = Icons.schedule_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: peminjaman.isTerlambat
              ? AppColors.error.withOpacity(0.4)
              : peminjaman.isSudahKembali
                  ? AppColors.divider
                  : AppColors.success.withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: statusColor.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Color indicator bar on the left
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            peminjaman.judulBuku,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusBadge(
                          label: statusLabel,
                          icon: statusIcon,
                          color: statusColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.person_outline_rounded,
                            size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          peminjaman.namaAnggota,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(color: AppColors.divider, height: 1),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _DateInfo(
                            label: 'Tgl Pinjam',
                            date: peminjaman.tglPinjam,
                          ),
                        ),
                        Expanded(
                          child: _DateInfo(
                            label: 'Harus Kembali',
                            date: peminjaman.tglHrsKembali,
                            color: peminjaman.isTerlambat
                                ? AppColors.error
                                : null,
                          ),
                        ),
                        if (peminjaman.tglKembali != null)
                          Expanded(
                            child: _DateInfo(
                              label: 'Dikembalikan',
                              date: peminjaman.tglKembali!,
                              color: AppColors.success,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _StatusBadge({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateInfo extends StatelessWidget {
  final String label;
  final DateTime date;
  final Color? color;

  const _DateInfo({
    required this.label,
    required this.date,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM yy', 'id_ID');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textHint,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          formatter.format(date),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final int count;
  final String label;
  final Color color;

  const _SummaryTile({
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withOpacity(0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
