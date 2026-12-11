import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/main.dart';

void main() {
  testWidgets('TaskFlow starts with an empty scaffold', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('navigation switches between both pages', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Menyelesaikan laporan praktikum'), findsOneWidget);

    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('Selesai: 1 dari 4 tugas'), findsOneWidget);

    await tester.tap(find.text('Tugas'));
    await tester.pumpAndSettle();
    expect(find.text('Menyelesaikan laporan praktikum'), findsOneWidget);
  });

  testWidgets('task list filters, toggles, deletes, and shows empty states', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsNWidgets(4));

    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada tugas yang selesai'), findsOneWidget);

    await tester.tap(find.text('Semua'));
    await tester.pumpAndSettle();
    for (var index = 0; index < 4; index++) {
      await tester.tap(find.byTooltip('Hapus tugas').first);
      await tester.pumpAndSettle();
    }
    expect(find.text('Belum ada tugas'), findsOneWidget);

    await tester.tap(find.text('Aktif'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada tugas aktif'), findsOneWidget);
  });

  testWidgets('add-task form validates input and adds a trimmed title', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tambah tugas'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Judul tugas wajib diisi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'abc');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Judul minimal 5 karakter'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '  Tugas baru  ');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Tugas baru'), findsOneWidget);
  });

  testWidgets('statistics stay synchronized and ignore the active filter', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Selesai: 2 dari 4 tugas'), findsOneWidget);

    await tester.tap(find.text('Tugas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aktif'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Selesai: 2 dari 4 tugas'), findsOneWidget);
  });

  testWidgets('full flow retains tasks after simulated failure and retry', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tambah tugas'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'abc');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Judul minimal 5 karakter'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(4));

    await tester.enterText(
      find.byType(TextFormField),
      'Tugas baru untuk audit',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Tugas baru untuk audit'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('Selesai: 2 dari 5 tugas'), findsOneWidget);

    await tester.tap(find.text('Tugas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Simulasi Gagal Muat'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Tugas baru untuk audit'), findsOneWidget);
  });
}
