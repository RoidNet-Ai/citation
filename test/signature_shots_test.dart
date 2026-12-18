import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citation/app.dart';
import 'package:citation/data/store.dart';

Future<void> _loadFonts() async {
  final en = FontLoader('Noto Sans')
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Bold.ttf'));
  await en.load();
  final ar = FontLoader('Almarai')
    ..addFont(rootBundle.load('assets/fonts/almarai/Almarai-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/almarai/Almarai-Bold.ttf'));
  await ar.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

const _seed = [
  {
    "id": "1",
    "author": "Smith, J.",
    "title": "Memory and the classroom",
    "year": 2021,
    "type": "book",
    "publisher": "Routledge",
    "url": "",
    "checked": true
  },
  {
    "id": "2",
    "author": "Idris, S.",
    "title": "Retrieval practice in secondary science",
    "year": 2023,
    "type": "article",
    "publisher": "Journal of Learning",
    "url": "https://example.org/article",
    "checked": true
  },
  {
    "id": "3",
    "author": "Hassan, A.",
    "title": "Assessment without levels",
    "year": 2019,
    "type": "web",
    "publisher": "Education Review",
    "url": "https://example.org/levels",
    "checked": false
  }
];

void main() {
  testWidgets('home screen with the signature surface', (tester) async {
    debugDisableShadows = false;
    await _loadFonts();
    SharedPreferences.setMockInitialValues({'records': jsonEncode(_seed)});
    final controller = await AppController.load();
    tester.view.physicalSize = const Size(1170, 4800);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/signature.png'));
    debugDisableShadows = true;
  });
}
