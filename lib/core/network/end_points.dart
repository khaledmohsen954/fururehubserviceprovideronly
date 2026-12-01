abstract final class EndPoints {
  static const origin = String.fromEnvironment(
    'FUTUREHUBE_API_ORIGIN',
    defaultValue: 'https://live.sairhub.com',
  );
  static const providerPrefix = '/api/v2/service-providers/';
  static String get baseUrl {
    final uri = Uri.parse(origin);
    if (uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        !['', '/'].contains(uri.path) ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException('Invalid HTTPS API origin');
    }
    return uri.resolve(providerPrefix).toString();
  }

  static const login = 'login',
      logout = 'logout',
      profile = 'employee/profile',
      branches = 'employee/branches',
      scanCode = 'scan-qrcode',
      scanVehicle = 'scan-vehicle-qrcode',
      fuelOrders = 'fuel-orders',
      products = 'orders',
      employeeReport = 'orders/report',
      services = 'services-orders',
      fuelDayReport = 'employee/day-report/fuel-orders',
      serviceDayReport = 'employee/day-report/service-orders',
      createFuel = 'fuel-orders/create-order',
      checkMeter = 'employee/check-odometer',
      readPlateAlternative = 'employee/read-plate2',
      readPlate = 'employee/read-plate',
      readMeter = 'employee/read-odometer',
      readPump = 'employee/read-pump';
}
