// Widget & unit tests for Smart Transit Driver app.

import 'package:flutter_test/flutter_test.dart';
import 'package:smarttransit_flutter_driver/core/models/driver_models.dart';
import 'package:smarttransit_flutter_driver/core/network/api_client.dart';
import 'package:smarttransit_flutter_driver/core/theme/theme_cubit.dart';
import 'package:smarttransit_flutter_driver/main.dart';

void main() {
  testWidgets('App smoke test - MyApp accepts ThemeCubit', (WidgetTester tester) async {
    final themeCubit = ThemeCubit();
    expect(() => MyApp(themeCubit: themeCubit), returnsNormally);
  });

  test('DriverProfile parses route, bus registration, and shift status', () {
    final profile = DriverProfile.fromJson({
      '_id': 'drv-1',
      'driverId': 'DR-101',
      'fullName': 'Kamal Perera',
      'email': 'kamal@example.com',
      'isOnShift': true,
      'currentBusRegistration': 'WP-NB-4321',
      'assignedRouteId': '138',
    });

    expect(profile.assignedRouteId, '138');
    expect(profile.busRegistration, 'WP-NB-4321');
    expect(profile.isOnShift, isTrue);
    expect(profile.initials, 'KP');
  });

  test('ApiClient falls back safely when dotenv is not loaded', () {
    expect(ApiClient.baseUrl, ApiClient.fallbackBaseUrl);
  });
}
