import 'package:flutter_test/flutter_test.dart';
import 'package:shabbas/data/meal_photo_store.dart';

void main() {
  test('stores, retrieves, and clears photos per week/day/meal', () {
    final store = MealPhotoStore();

    expect(store.pathFor(0, 0, 'Breakfast'), isNull);

    store.set(0, 0, 'Breakfast', '/tmp/a.jpg');
    store.set(1, 0, 'Breakfast', '/tmp/b.jpg');

    expect(store.pathFor(0, 0, 'Breakfast'), '/tmp/a.jpg');
    expect(store.pathFor(1, 0, 'Breakfast'), '/tmp/b.jpg');
    expect(store.all.length, 2);

    store.clearWeek(0);
    expect(store.pathFor(0, 0, 'Breakfast'), isNull);
    expect(store.pathFor(1, 0, 'Breakfast'), '/tmp/b.jpg');
    expect(store.all.length, 1);

    store.loadAll({});
    expect(store.all, isEmpty);
  });

  test('loadAll restores a persisted snapshot', () {
    final store = MealPhotoStore();
    store.loadAll({'2|3|Lunch': '/tmp/lunch.jpg'});

    expect(store.pathFor(2, 3, 'Lunch'), '/tmp/lunch.jpg');
  });
}
