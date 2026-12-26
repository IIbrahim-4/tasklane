import 'package:flutter_test/flutter_test.dart';
import 'package:tasklane/task.dart';

void main() {
  test('tasks survive JSON round trip', () {
    const task = Task(id: '1', title: 'Plan sprint', priority: Priority.high);
    final restored = decodeTasks(encodeTasks([task])).single;
    expect(restored.title, task.title);
    expect(restored.priority, Priority.high);
    expect(restored.copyWith(done: true).done, isTrue);
  });
}
