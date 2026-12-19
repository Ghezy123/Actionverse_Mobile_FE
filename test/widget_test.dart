import 'package:flutter_test/flutter_test.dart';
import 'package:actionverse_mobile/core/utils/action_guard.dart';
import 'package:actionverse_mobile/core/utils/validators.dart';

void main() {
  test('ActionGuard prevents concurrent double-submit', () async {
    final guard = ActionGuard();
    int count = 0;

    final f1 = guard.runLocked('checkout', () async {
      await Future.delayed(const Duration(milliseconds: 50));
      count++;
      return true;
    });
    final f2 = guard.runLocked('checkout', () async {
      count++;
      return true;
    });

    final results = await Future.wait([f1, f2]);
    expect(count, 1);
    expect(results[0], true);
    expect(results[1], null);
  });

  test('Validators validate email, password, and postal code', () {
    expect(Validators.email('invalid'), isNotNull);
    expect(Validators.email('raka@actionverse.id'), isNull);
    expect(Validators.password('123'), isNotNull);
    expect(Validators.password('User123!'), isNull);
    expect(Validators.postalCode('123'), isNotNull);
    expect(Validators.postalCode('12345'), isNull);
  });
}
