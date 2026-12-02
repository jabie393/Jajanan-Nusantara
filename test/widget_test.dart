import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jajanan_nusantara/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
    'Navigates from Welcome screen through Home, Search, Detail sub-tabs, and Favorites',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const JajananNusantaraApp());
      await tester.pumpAndSettle();

      // Verify Welcome Screen (Screen 1).
      expect(find.text('Ensiklopedia\nDigital'), findsOneWidget);
      expect(find.text('Jajanan\nNusantara'), findsOneWidget);
      expect(find.text('Jawa Timur\n(Se-Blitar Raya)'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);

      // Tap "Masuk" to enter Koleksi Jajanan (Screen 2).
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Koleksi Jajanan'), findsOneWidget);
      expect(find.text('Klepon'), findsOneWidget);
      expect(find.text('Apem Contong'), findsOneWidget);
      expect(find.text('Wajik Kletik'), findsOneWidget);

      // Filter using the search input.
      await tester.enterText(find.byType(TextField), 'Klepon');
      await tester.pumpAndSettle();
      final Finder kleponCard = find.descendant(
        of: find.byType(GridView),
        matching: find.text('Klepon'),
      );
      expect(kleponCard, findsOneWidget);
      expect(find.text('Apem Contong'), findsNothing);

      // Open Klepon detail screen (Screen 4 - Profil / Sejarah & Budaya).
      await tester.tap(kleponCard);
      await tester.pumpAndSettle();

      expect(find.text('Sejarah & Budaya'), findsOneWidget);
      expect(find.text('Asal Daerah'), findsOneWidget);
      expect(find.text('Jenis'), findsOneWidget);
      expect(find.text('Cita Rasa'), findsOneWidget);
      expect(find.text('Sejarah Singkat'), findsOneWidget);

      // Switch to Bahan sub-tab (Screen 5).
      await tester.ensureVisible(find.text('Bahan'));
      await tester.tap(find.text('Bahan'));
      await tester.pumpAndSettle();
      expect(find.text('Bahan'), findsWidgets);

      // Switch to Video Edukasi sub-tab (Screen 6) — verify lazy thumbnail play icon.
      await tester.ensureVisible(find.text('Video Edukasi'));
      await tester.tap(find.text('Video Edukasi'));
      await tester.pumpAndSettle();
      expect(find.text('Langkah Pembuatan'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

      // Mark Klepon as favorite.
      await tester.ensureVisible(find.byTooltip('Tambah ke favorit'));
      await tester.tap(find.byTooltip('Tambah ke favorit'));
      await tester.pumpAndSettle();

      // Return to MainShellScreen and swipe left to Favorit tab (Screen 3).
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();

      expect(find.text('Favorit'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const PageStorageKey<String>('favorites_grid')),
          matching: find.text('Klepon'),
        ),
        findsOneWidget,
      );

      // Swipe right back to Koleksi Jajanan (Screen 2).
      await tester.drag(find.byType(PageView), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Koleksi Jajanan'), findsOneWidget);
    },
  );
}
