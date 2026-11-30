import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  testWidgets(
    'education form validates, summarizes, and opens from navigation',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final apiClient = ApiClient(
        client: MockClient((request) async {
          if (request.url.path == '/api/v1/auth/token/') {
            return http.Response('{"token":"test-token"}', 200);
          }
          if (request.url.path == '/api/v1/education/' &&
              request.method == 'GET') {
            expect(request.headers['Authorization'], isNull);
            return http.Response(
              jsonEncode([
                {
                  'id': 'education-id',
                  'institution': 'Universitas UI',
                  'degree': 'S1',
                  'description': 'Program studi Informatika',
                  'start_year': 2020,
                  'end_year': 2029,
                  'institution_url': 'https://cs.ui.ac.id',
                  'star_count': 2,
                  'is_starred': false,
                },
              ]),
              200,
            );
          }
          if (request.url.path == '/api/v1/education/' &&
              request.method == 'POST') {
            expect(request.headers['Authorization'], 'Token test-token');
            return http.Response(
              jsonEncode({
                'id': 'education-id',
                ...jsonDecode(request.body) as Map<String, dynamic>,
              }),
              201,
            );
          }
          return http.Response('', 404);
        }),
      );
      await tester.pumpWidget(MyApp(apiClient: apiClient));

      await tester.tap(find.text('Tambah Edukasi'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'student');
      await tester.enterText(find.byType(TextFormField).at(1), 'password');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();
      expect(find.text('Institusi Pendidikan'), findsOneWidget);

      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Nama institusi tidak boleh kosong.'), findsOneWidget);
      expect(
        find.text('Jenjang atau gelar pendidikan tidak boleh kosong.'),
        findsOneWidget,
      );
      expect(find.text('Edukasi berhasil ditambahkan!'), findsNothing);

      final fields = find.byType(TextFormField);
      await tester.ensureVisible(fields.at(0));
      await tester.enterText(fields.at(0), '   ');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Nama institusi tidak boleh kosong.'), findsOneWidget);

      await tester.enterText(fields.at(0), 'Universitas UI');
      await tester.enterText(fields.at(1), 'Ilmu Komputer');
      await tester.ensureVisible(fields.at(2));
      await tester.enterText(fields.at(2), 'Pendidikan Ilmu Komputer');
      await tester.ensureVisible(fields.at(3));
      await tester.enterText(fields.at(3), '2020');
      await tester.ensureVisible(fields.at(4));
      await tester.enterText(fields.at(4), '2019');
      await tester.ensureVisible(find.text('Simpan'));
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(
        find.text('Tahun selesai tidak boleh sebelum tahun mulai.'),
        findsOneWidget,
      );
      expect(find.text('Edukasi berhasil ditambahkan!'), findsNothing);

      await tester.enterText(fields.at(4), '2029');
      await tester.tap(find.text('Simpan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Edukasi berhasil ditambahkan!'), findsOneWidget);
      expect(find.text('Universitas UI tersimpan di server.'), findsOneWidget);

      await tester.tap(find.text('Lihat Daftar'));
      await tester.pumpAndSettle();
      expect(find.text('Universitas UI'), findsWidgets);
      await tester.tap(find.text('Universitas UI').last);
      await tester.pumpAndSettle();
      expect(find.text('Tahun selesai: 2029'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Education'));
      await tester.pumpAndSettle();
      expect(find.text('Pendidikan'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Education'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Edukasi'), findsOneWidget);
    },
  );
}
