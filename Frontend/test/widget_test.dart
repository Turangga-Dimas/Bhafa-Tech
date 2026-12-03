import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_umkm/main.dart';
import 'package:frontend_umkm/models/user_model.dart';
import 'package:frontend_umkm/screens/auth/register_screen.dart';
import 'package:frontend_umkm/screens/profile/edit_profile_screen.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MyApp), findsOneWidget);
  });

  testWidgets('seller registration shows store fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

    expect(find.text('Nama Toko'), findsNothing);
    await tester.tap(find.text('Penjual'));
    await tester.pumpAndSettle();

    expect(find.text('Nama Toko'), findsOneWidget);
    expect(find.text('Deskripsi Toko (opsional)'), findsOneWidget);
  });

  testWidgets('seller profile can edit contact and store details', (
    WidgetTester tester,
  ) async {
    final user = UserModel(
      id: 1,
      name: 'Penjual',
      email: 'seller@example.com',
      phone: '08123456789',
      address: 'Alamat toko',
      role: 'umkm',
      storeName: 'Toko Penjual',
      storeDescription: 'Komponen PC',
    );

    await tester.pumpWidget(MaterialApp(home: EditProfileScreen(user: user)));

    expect(find.text('Nama lengkap'), findsOneWidget);
    expect(find.text('Nomor telepon'), findsOneWidget);
    expect(find.text('Alamat pengiriman'), findsOneWidget);
    expect(find.text('Nama toko'), findsOneWidget);
    expect(find.text('Deskripsi toko (opsional)'), findsOneWidget);
  });
}
