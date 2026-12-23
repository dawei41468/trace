import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trace/constants.dart';

void main() {
  test('app version constants match pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('version: $kAppVersion+$kAppBuild'), isTrue);
  });
}
