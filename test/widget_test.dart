import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lokara/core/theme/app_colors.dart';
import 'package:lokara/core/theme/app_theme.dart';
import 'package:lokara/core/widgets/state_views.dart';

void main() {
  testWidgets('AppTheme builds Harbor Estuary color scheme', (tester) async {
    final theme = AppTheme.build();
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.colorScheme.secondary, AppColors.secondary);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
  });

  testWidgets('EmptyStateView renders title and message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyStateView(
            icon: Icons.inventory_2_outlined,
            title: 'Belum ada produk',
            message: 'Produk akan tampil di sini.',
          ),
        ),
      ),
    );
    expect(find.text('Belum ada produk'), findsOneWidget);
    expect(find.text('Produk akan tampil di sini.'), findsOneWidget);
    expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
  });

  testWidgets('ErrorStateView exposes retry action', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorStateView(
            message: 'Gagal memuat data.',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );
    expect(find.text('Gagal memuat data.'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    expect(retried, isTrue);
  });
}
