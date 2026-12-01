abstract final class Validators {
  static String digits(String value) {
    final b = StringBuffer();
    for (final r in value.trim().runes) {
      if (r >= 0x660 && r <= 0x669) {
        b.writeCharCode(r - 0x660 + 48);
      } else if (r >= 0x6F0 && r <= 0x6F9) {
        b.writeCharCode(r - 0x6F0 + 48);
      } else {
        b.writeCharCode(r == 0x66B ? 46 : r);
      }
    }
    return b.toString();
  }

  static bool saudiMobile(String value) =>
      RegExp(r'^05[0-9]{8}$').hasMatch(digits(value));
  static bool otp(String value) =>
      RegExp(r'^[0-9]{6}$').hasMatch(digits(value));
}
