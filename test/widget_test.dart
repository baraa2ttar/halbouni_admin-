import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halbouni_admin/core/services/setup_service_locator.dart';
import 'package:halbouni_admin/core/widgets/custom_button.dart';
import 'package:halbouni_admin/features/auth/presentation/views/auth_login_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Widget _wrap(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(1440, 900),
    builder: (_, __) => MaterialApp(home: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://test.supabase.co',
      // anonKey is deprecated in favor of publishableKey as of a recent
      // supabase_flutter release.
      publishableKey: 'test-anon-key',
    );
    setupServiceLocator();
  });

  testWidgets('CustomButton shows label', (tester) async {
    await tester.pumpWidget(
      _wrap(const Scaffold(body: CustomButton(label: 'Sign In'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('Login view shows Halbouni Admin title', (tester) async {
    await tester.pumpWidget(_wrap(const AuthLoginView()));
    await tester.pumpAndSettle();

    expect(find.text('Halbouni Admin'), findsOneWidget);
  });
}
