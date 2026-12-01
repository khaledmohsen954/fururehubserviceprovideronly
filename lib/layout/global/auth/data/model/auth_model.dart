import 'package:equatable/equatable.dart';
import 'package:futurehube/core/network/json_values.dart';

class ProviderProfile extends Equatable {
  const ProviderProfile({
    this.id,
    this.name,
    this.phone,
    this.company,
    this.photo,
  });
  final String? id, name, phone, company, photo;
  factory ProviderProfile.fromJson(Object? value, String language) {
    final data = JsonValues.envelope(value);
    final user = JsonValues.object(
      data['employee'] ?? data['user'] ?? data['service_provider'] ?? data,
    );
    final profile = ProviderProfile(
      id: JsonValues.text(user['id'] ?? user['employee_id']),
      name: JsonValues.label(user['name'] ?? user['full_name'], language),
      phone: JsonValues.text(user['mobile'] ?? user['phone']),
      company: JsonValues.label(
        user['company'] ?? user['company_name'],
        language,
      ),
      photo: JsonValues.text(user['image'] ?? user['photo'] ?? user['avatar']),
    );
    // A generic success envelope cannot establish an employee session.
    if (profile.id == null && profile.name == null && profile.phone == null) {
      throw const FormatException();
    }
    return profile;
  }

  @override
  List<Object?> get props => [id, name, phone, company, photo];
}

class AccountChoice extends Equatable {
  const AccountChoice(this.id, this.name);
  final String id, name;

  @override
  List<Object?> get props => [id, name];
}

class AuthReply {
  const AuthReply({this.token, this.accounts = const []});
  final String? token;
  final List<AccountChoice> accounts;
  factory AuthReply.fromJson(Object? raw, String lang) {
    final j = JsonValues.envelope(raw);
    final token = JsonValues.text(j['token'] ?? j['api_token']);
    final accounts = <AccountChoice>[];
    for (final row in JsonValues.rows(j['punchers'] ?? j['accounts'])) {
      final id = JsonValues.text(row['puncher_id'] ?? row['id']);
      final name = JsonValues.label(row['name'] ?? row['company_name'], lang);
      if (id != null && name != null) accounts.add(AccountChoice(id, name));
    }
    if (token == null && accounts.isEmpty) throw const FormatException();
    return AuthReply(token: token, accounts: accounts);
  }
}
