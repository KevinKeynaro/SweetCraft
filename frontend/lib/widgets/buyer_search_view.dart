import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/api.dart';
import 'dashboard_states.dart';
import 'product_card.dart';

/// Tab "Search" pembeli: menampilkan seluruh menu kue dari backend.
///
/// Sesuai permintaan, halaman ini hanya menampilkan daftar produk tanpa
/// kolom pencarian dan tanpa aksi ketuk pada kartu.
class BuyerSearchView extends StatefulWidget {
  const BuyerSearchView({super.key, this.initialCakes});

  /// Opsional untuk pengujian widget tanpa memanggil API langsung.
  final List<Map<String, dynamic>>? initialCakes;

  @override
  State<BuyerSearchView> createState() => _BuyerSearchViewState();
}

class _BuyerSearchViewState extends State<BuyerSearchView> {
  List<Map<String, dynamic>> _cakes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.initialCakes != null) {
      _cakes = widget.initialCakes!
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    if (widget.initialCakes != null) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await ApiService.get('/cakes');
      final cakes =
          ((res as Map<String, dynamic>?)?['cakes'] as List?)
              ?.cast<Map<String, dynamic>>() ??
          <Map<String, dynamic>>[];

      if (!mounted) return;
      setState(() {
        _cakes = cakes;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat menu kue. Periksa koneksi lalu coba lagi.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Text(
              'Cari Kue',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF2B2118),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              'Seluruh menu kue SweetCraft.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: const Color(0xFF6E5D4F),
              ),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const DashboardLoadingState();
    }

    if (_error != null) {
      return DashboardErrorState(message: _error!, onRetry: _load);
    }

    if (_cakes.isEmpty) {
      return const DashboardEmptyState(
        icon: Icons.cake_outlined,
        title: 'Belum Ada Menu Kue',
        message: 'Etalase toko belum berisi produk.',
      );
    }

    // LayoutBuilder memakai lebar yang benar-benar tersedia (bukan MediaQuery)
    // agar jumlah kolom tetap tepat di layar sempit.
    // Sumber: https://api.flutter.dev/flutter/widgets/LayoutBuilder-class.html
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: _cakes.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.66,
          ),
          itemBuilder: (context, index) => ProductCard(cake: _cakes[index]),
        );
      },
    );
  }
}
