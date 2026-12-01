import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bengkelpintar/core/role/role_provider.dart';
import 'package:bengkelpintar/core/theme/app_icons.dart';
import 'package:bengkelpintar/core/theme/app_theme.dart';
import 'package:bengkelpintar/core/widgets/app_search_bar.dart';
import 'package:bengkelpintar/core/widgets/product_card.dart';
import 'package:bengkelpintar/core/widgets/product_image.dart';
import 'package:bengkelpintar/data/models/jasa.dart';
import 'package:bengkelpintar/data/models/kategori.dart';
import 'package:bengkelpintar/data/models/mutasi_stok.dart';
import 'package:bengkelpintar/data/models/produk.dart';
import 'package:bengkelpintar/features/pos/catalog_screen.dart';
import 'package:bengkelpintar/features/pos/product_detail_screen.dart';
import 'package:bengkelpintar/features/pos/product_form_screen.dart';
import 'package:bengkelpintar/services/service_interfaces.dart';

class _FakeProdukService implements ProdukService {
  _FakeProdukService(this.items);
  final List<Produk> items;

  @override
  Future<List<Produk>> listProducts({String? query}) async => items;

  @override
  Future<Produk> addProduct(Produk product) async {
    items.add(product);
    return product;
  }

  @override
  Future<Produk> updateProduct(Produk product) async => product;

  @override
  Future<void> deactivateProduct(int id) async {}

  @override
  Future<Produk> adjustStock(
    int id, {
    required int jumlah,
    required String alasan,
  }) async => items.firstWhere((e) => e.id == id);

  @override
  Future<List<MutasiStok>> listStockMovements(int id) async => const [];

  @override
  Future<Produk> uploadProductPhoto(int id, String filePath) async =>
      items.firstWhere((e) => e.id == id).copyWith(fotoUrl: filePath);

  @override
  Future<Produk> deleteProductPhoto(int id) async =>
      items.firstWhere((e) => e.id == id).copyWith(clearFotoUrl: true);
}

class _FakeJasaService implements JasaService {
  @override
  Future<List<Jasa>> listServices({String? query}) async => const [];
  @override
  Future<Jasa> addService(Jasa service) async => service;
  @override
  Future<Jasa> updateService(Jasa service) async => service;
  @override
  Future<void> deactivateService(int id) async {}
}

class _FakeKategoriService implements KategoriService {
  @override
  Future<List<Kategori>> listCategories({String? query}) async => const [
    Kategori(id: 1, nama: 'Pengapian', aktif: true),
  ];
  @override
  Future<Kategori> addCategory(Kategori category) async => category;
  @override
  Future<Kategori> updateCategory(Kategori category) async => category;
  @override
  Future<void> deactivateCategory(int id) async {}
}

void main() {
  test('Produk mendukung foto_url dan copyWith(clearFotoUrl)', () {
    final p = Produk.fromJson({
      'id': 1,
      'nama': 'Busi NGK',
      'kategori_id': 1,
      'kategori_nama': 'Pengapian',
      'harga': 25000,
      'stok': 5,
      'stok_minimum': 2,
      'aktif': true,
      'foto_url': '/uploads/produk/busi.jpg',
    });
    expect(p.fotoUrl, '/uploads/produk/busi.jpg');
    expect(p.toJson()['foto_url'], '/uploads/produk/busi.jpg');

    final cleared = p.copyWith(clearFotoUrl: true);
    expect(cleared.fotoUrl, isNull);
    expect(cleared.toJson().containsKey('foto_url'), isFalse);
  });

  testWidgets('AppSearchBar sembunyikan filter saat null dan tampilkan tombol hapus', (
    tester,
  ) async {
    String latest = '';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppSearchBar(
            hintText: 'Cari produk',
            onChanged: (v) => latest = v,
          ),
        ),
      ),
    );

    expect(find.byIcon(AppIcons.tune), findsNothing);
    expect(find.byIcon(AppIcons.close), findsNothing);

    await tester.enterText(find.byType(TextField), 'busi');
    await tester.pump();
    expect(latest, 'busi');
    expect(find.byIcon(AppIcons.close), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pump();
    expect(latest, '');
    expect(find.byIcon(AppIcons.close), findsNothing);
  });

  testWidgets('ProductFormScreen menampilkan area pilih foto dan Stok Minimum', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<KategoriService>.value(value: _FakeKategoriService()),
          Provider<ProdukService>.value(value: _FakeProdukService([])),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const ProductFormScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Foto Produk'), findsOneWidget);
    expect(find.text('Pilih Foto'), findsOneWidget);
    expect(find.text('Stok Minimum'), findsOneWidget);
    expect(find.byType(ProductImage), findsOneWidget);
  });

  testWidgets('ProductDetailScreen menyediakan tombol ubah produk untuk admin', (
    tester,
  ) async {
    const product = Produk(
      id: 1,
      nama: 'Busi NGK Standar',
      kategoriId: 1,
      kategoriNama: 'Pengapian',
      harga: 25000,
      stok: 4,
      stokMinimum: 2,
      aktif: true,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => RoleProvider()..setRole(UserRole.admin),
          ),
          Provider<ProdukService>.value(value: _FakeProdukService([product])),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const ProductDetailScreen(product: product),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Ubah produk'), findsOneWidget);
  });

  testWidgets('CatalogScreen mendukung toggle tampilan daftar ke grid foto', (
    tester,
  ) async {
    const product = Produk(
      id: 1,
      nama: 'Oli Mesin 1 Liter',
      kategoriId: 2,
      kategoriNama: 'Pelumas',
      harga: 55000,
      stok: 10,
      stokMinimum: 2,
      aktif: true,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => RoleProvider()..setRole(UserRole.admin),
          ),
          Provider<ProdukService>.value(value: _FakeProdukService([product])),
          Provider<JasaService>.value(value: _FakeJasaService()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const CatalogScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProductCard), findsNothing);
    await tester.tap(find.byTooltip('Tampilan grid foto'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsOneWidget);
  });
}
