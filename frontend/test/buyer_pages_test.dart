import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/widgets/buyer_search_view.dart';
import 'package:frontend/widgets/profile_view.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(backgroundColor: const Color(0xFFFDFBF7), body: child),
  );
}

void main() {
  testWidgets(
    'BuyerSearchView menampilkan produk tanpa kolom pencarian dan tanpa aksi ketuk',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrap(
          const BuyerSearchView(
            initialCakes: [
              {
                'name': 'Tart Stroberi',
                'category': 'Tart',
                'price': 75000,
                'stock': 3,
                'image_url': null,
              },
            ],
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Cari Kue'), findsOneWidget);
      expect(find.text('Tart Stroberi'), findsOneWidget);
      expect(find.text('Rp75.000'), findsOneWidget);

      // Tidak ada input pencarian sama sekali.
      expect(find.byType(TextField), findsNothing);

      // Kartu produk tidak bisa diketuk.
      final inkWell = tester.widget<InkWell>(find.byType(InkWell));
      expect(inkWell.onTap, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('BuyerSearchView menampilkan empty state saat belum ada produk', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const BuyerSearchView(initialCakes: [])));
    await tester.pump();

    expect(find.text('Belum Ada Menu Kue'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProfileView menampilkan avatar, username, role, dan tombol keluar', (
    tester,
  ) async {
    var loggedOut = false;

    await tester.pumpWidget(
      _wrap(
        ProfileView(
          name: 'Siti Pembeli',
          role: 'pembeli',
          onLogout: () => loggedOut = true,
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    expect(find.text('Halo, Siti Pembeli'), findsOneWidget);
    expect(find.text('Masuk sebagai Pembeli.'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pump();
    expect(loggedOut, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProfileView memakai label role Penjual untuk penjual', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        ProfileView(name: 'Budi', role: 'penjual', onLogout: () {}),
      ),
    );
    await tester.pump();

    expect(find.text('Masuk sebagai Penjual.'), findsOneWidget);
  });
}
