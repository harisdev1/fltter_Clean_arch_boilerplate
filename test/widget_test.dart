import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_clean_arch_boilerplate/app.dart';
import 'package:flutter_clean_arch_boilerplate/core/di/injection.dart';
import 'package:flutter_clean_arch_boilerplate/core/env/env.dart';
import 'package:flutter_clean_arch_boilerplate/core/storage/local_storage.dart';
import 'package:flutter_clean_arch_boilerplate/core/utils/device_info_service.dart';

void main() {
  testWidgets('login routes to OTP and an invalid code stays recoverable', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FlutterSecureStorage.setMockInitialValues({});
    getIt.registerSingleton(
      const AppConfig(Flavor.staging, 'https://taskline.invalid', '', true),
    );
    getIt.registerSingleton(const DeviceDetails(platform: 'test'));
    configureDependencies('staging');

    await tester.pumpWidget(const TasklineApp());
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'not-an-email');
    await tester.tap(find.text('Continue with email'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Verify your email'), findsNothing);
    await tester.enterText(find.byType(TextFormField), 'demo@example.com');
    await tester.tap(find.text('Continue with email'));
    await tester.pumpAndSettle();
    expect(find.text('Verify your email'), findsOneWidget);
    expect(find.text('Demo code: 123456'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), '111111');
    await tester.pumpAndSettle();
    expect(find.text('That code is incorrect or expired.'), findsOneWidget);
    final changeEmail = find.text('Change email');
    await tester.ensureVisible(changeEmail);
    await tester.pumpAndSettle();
    await tester.tap(changeEmail);
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('demo@example.com'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await getIt.reset();
  });

  testWidgets('successful OTP opens tasks and task changes survive a restart', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FlutterSecureStorage.setMockInitialValues({});
    getIt.registerSingleton(
      const AppConfig(Flavor.staging, 'https://taskline.invalid', '', true),
    );
    getIt.registerSingleton(const DeviceDetails(platform: 'test'));
    configureDependencies('staging');
    await getIt.unregister<LocalStorage>();
    getIt.registerSingleton<LocalStorage>(_MemoryStorage());

    await tester.pumpWidget(const TasklineApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'demo@example.com');
    await tester.tap(find.text('Continue with email'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '12a34b56');
    await tester.pumpAndSettle();
    expect(find.text('My tasks'), findsOneWidget);

    await tester.tap(find.text('New task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Verify staging');
    await tester.pump();
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();
    expect(find.text('Verify staging'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 complete'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const TasklineApp());
    await tester.pumpAndSettle();
    expect(find.text('Verify staging'), findsOneWidget);
    expect(find.text('1 of 1 complete'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await getIt.reset();
  });
}

class _MemoryStorage implements LocalStorage {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }
}
