import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'package:citation/data/store.dart';

// Progress is one map keyed by step id. When every chapter shared t1, t2 and
// t3, ticking one step advanced the same step in all nine sections, and the
// library's bars read zero while the seed said fifteen steps were done.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every step id in the library is unique, and names its chapter', () async {
    SharedPreferences.setMockInitialValues({});
    final c = await AppController.load();
    final ids = <String>[];
    for (final chapter in c.content.chapters) {
      for (final item in chapter.items) {
        for (final task in item.tasks) {
          ids.add(task.id);
          expect(task.id, startsWith('${chapter.id}-'),
              reason: '${task.id} sits in ${chapter.id} but does not say so');
        }
      }
    }
    expect(ids.length, 78, reason: 'the library still holds every step');
    expect(ids.toSet().length, ids.length,
        reason: 'two steps share an id, so ticking one ticks the other');
  });

  test('ticking one step advances one step', () async {
    SharedPreferences.setMockInitialValues({});
    final c = await AppController.load();
    final first = c.content.chapters.first;
    final id = first.items.first.tasks.first.id;
    await c.toggleTask(id);
    expect(c.chapterDone(first), 1);
    for (final chapter in c.content.chapters.skip(1)) {
      expect(c.chapterDone(chapter), 0,
          reason: '${chapter.id} advanced without being touched');
    }
    expect(c.totalDone, 1);
  });

  test('a map written before the fix is ignored, not destroyed', () async {
    SharedPreferences.setMockInitialValues({
      'tasks': jsonEncode({'t1': true, 't2': true, 't3': true}),
    });
    final c = await AppController.load();
    for (final chapter in c.content.chapters) {
      expect(c.chapterDone(chapter), 0,
          reason: 'an old shared key cannot be attributed to ${chapter.id}');
    }
    expect(c.totalDone, 0, reason: 'no guess is counted as progress');
    expect(c.taskState.keys, containsAll(<String>['t1', 't2', 't3']),
        reason: 'nothing of the reader\'s was deleted');
  });
}
