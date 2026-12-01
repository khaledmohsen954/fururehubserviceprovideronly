import 'package:futurehube/core/network/json_values.dart';
import 'package:futurehube/core/utils/validators.dart';

class FuelQuote {
  const FuelQuote(this.litres100, this.amount100);
  final int litres100, amount100;
  String get quantity => (litres100 / 100).toStringAsFixed(2);
  String get total => (amount100 / 100).toStringAsFixed(2);
  static FuelQuote? calculate(
    String text,
    num price, {
    required bool byLitres,
  }) {
    final clean = Validators.digits(text);
    if (!RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(clean) ||
        !price.isFinite ||
        price <= 0) {
      return null;
    }
    // Decimal arithmetic keeps half-halala and half-centilitre ties consistent.
    final parts = clean.split('.');
    final value =
        int.parse(parts.first) * 100 +
        int.parse((parts.length == 1 ? '' : parts.last).padRight(2, '0'));
    final unit = price.toString().split('.');
    if (!RegExp(r'^\d{1,8}(\.\d{1,8})?$').hasMatch(price.toString())) {
      return null;
    }
    final scale = BigInt.from(10).pow(unit.length == 1 ? 0 : unit.last.length);
    final numerator = BigInt.parse(unit.join());
    int rounded(BigInt n, BigInt d) =>
        ((n * BigInt.two + d) ~/ (d * BigInt.two)).toInt();
    final litres = byLitres
        ? value
        : rounded(BigInt.from(value) * scale, numerator);
    final amount = byLitres
        ? rounded(BigInt.from(value) * numerator, scale)
        : value;
    return litres <= 0 || amount <= 0 ? null : FuelQuote(litres, amount);
  }
}

class FuelDraft {
  const FuelDraft(
    this.vehicleId,
    this.driverId,
    this.fuelId,
    this.quote, {
    this.shortOrder = false,
  });
  final bool shortOrder;
  final String vehicleId, driverId, fuelId;
  final FuelQuote quote;
  JsonMap toJson() => {
    'vehicle_id': vehicleId,
    'driver_id': driverId,
    'fuel_id': fuelId,
    'quantity': quote.quantity,
    'total_price': quote.total,
  };
}
