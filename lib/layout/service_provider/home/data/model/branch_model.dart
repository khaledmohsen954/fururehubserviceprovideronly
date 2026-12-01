import 'package:equatable/equatable.dart';
import 'package:futurehube/core/network/json_values.dart';

class BranchModel extends Equatable {
  const BranchModel(this.id, this.name, this.balance);
  final String id, name;
  final num? balance;
  factory BranchModel.fromJson(JsonMap j, String lang) {
    final id = JsonValues.text(j['id'] ?? j['branch_id']);
    if (id == null) throw const FormatException();
    return BranchModel(
      id,
      JsonValues.label(j['name'] ?? j['branch_name'], lang) ?? id,
      JsonValues.number(j['fuel_balance'] ?? j['balance']),
    );
  }
  @override
  List<Object?> get props => [id, name, balance];
}
