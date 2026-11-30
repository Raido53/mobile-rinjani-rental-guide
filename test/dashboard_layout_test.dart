import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rinjani_rental_guide/config/role_router.dart';
import 'package:rinjani_rental_guide/models/app_user.dart';
import 'package:rinjani_rental_guide/models/auth_session.dart';
import 'package:rinjani_rental_guide/services/auth_repository.dart';

void main() {
  testWidgets('customer dashboard lays out on a wide viewport', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final session = AuthSession(
      token: 'demo-token',
      user: const AppUser(
        id: 1,
        name: 'Pendaki Rinjani',
        email: 'pendaki@example.com',
        role: UserRole.customer,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: RoleRouter.homeFor(
          authRepository: AuthRepository(),
          session: session,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Penyewaan aktif'), findsOneWidget);
  });
}
