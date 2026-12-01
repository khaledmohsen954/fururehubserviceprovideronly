import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:futurehube/core/custom_widgets/custom_app_bar.dart';
import 'package:futurehube/core/custom_widgets/custom_button.dart';
import 'package:futurehube/core/custom_widgets/custom_form_field.dart';
import 'package:futurehube/core/locale/app_locale_key.dart';
import 'package:futurehube/core/network/json_values.dart';
import 'package:futurehube/core/routes/routes_name.dart';
import 'package:futurehube/core/services/photo_evidence.dart';
import 'package:futurehube/core/utils/navigator_methods.dart';
import 'package:futurehube/core/utils/validators.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../fulfilment/data/model/fuel_draft.dart';
import '../../fulfilment/presentation/cubit/create_fuel_cubit.dart';
import '../../fulfilment/presentation/widget/fuel_amount_section.dart';
import '../data/model/scan_result.dart';
import 'widget/vehicle_selection.dart';

class VehicleScreen extends StatefulWidget {
  const VehicleScreen(this.scan, {super.key});
  final ScanResult scan;
  @override
  State<VehicleScreen> createState() => _VehicleState();
}

class _VehicleState extends State<VehicleScreen> {
  final amount = TextEditingController(), reading = TextEditingController();
  JsonMap? driver, fuel;
  bool byLitres = true;
  String? validation;
  JsonMap get vehicle => widget.scan.vehicle ?? {};
  JsonMap get fuelInfo => {...JsonValues.object(fuel?['fuel']), ...?fuel};
  num? get price => JsonValues.number(
    fuelInfo['price_per_liter'] ??
        fuelInfo['price_per_litre'] ??
        fuelInfo['unit_price'] ??
        fuelInfo['price'],
  );
  FuelQuote? get quote => price == null
      ? null
      : FuelQuote.calculate(amount.text, price!, byLitres: byLitres);
  bool get needsImage =>
      !widget.scan.shortOrder &&
      JsonValues.flag(vehicle['is_meter_image_required']);
  bool get needsReading => JsonValues.flag(vehicle['is_meter_number_required']);
  num? get balance =>
      JsonValues.number(driver?['wallet_balance'] ?? driver?['balance']);
  num? get remainingLitres => JsonValues.number(
    fuelInfo['remaining_liters'] ?? vehicle['remaining_liters'],
  );
  @override
  void initState() {
    super.initState();
    if (widget.scan.drivers.length == 1) driver = widget.scan.drivers.single;
    if (widget.scan.fuels.length == 1) fuel = widget.scan.fuels.single;
  }

  @override
  void dispose() {
    amount.dispose();
    reading.dispose();
    super.dispose();
  }

  Future<void> meter() async {
    final photo = await NavigatorMethods.pushNamed<CapturedPhoto>(
      RoutesName.capture,
      arguments: AppLocaleKey.captureMeter,
    );
    if (photo == null) return;
    try {
      if (!mounted) return;
      final cubit = context.read<CreateFuelCubit>();
      await NavigatorMethods.whileLoading(() => cubit.verifyMeter(photo));
      if (mounted && cubit.state.meter.data != null) {
        reading.text = cubit.state.meter.data!;
      }
    } finally {
      await photo.discard();
    }
  }

  Future<void> submit() async {
    final cubit = context.read<CreateFuelCubit>(), q = quote;
    final vehicleId = JsonValues.text(vehicle['id'] ?? vehicle['vehicle_id']),
        driverId = JsonValues.text(driver?['driver_id'] ?? driver?['id']),
        fuelId = JsonValues.text(fuelInfo['fuel_id'] ?? fuelInfo['id']);
    final key = driverId == null
        ? AppLocaleKey.selectDriver
        : fuelId == null
        ? AppLocaleKey.noFuel
        : vehicleId == null
        ? AppLocaleKey.invalidOrder
        : q == null
        ? AppLocaleKey.amountInvalid
        : (balance != null && q.amount100 > (balance! * 100).round()) ||
              (remainingLitres != null &&
                  q.litres100 > (remainingLitres! * 100).round())
        ? AppLocaleKey.limitExceeded
        : needsImage && cubit.state.meter.data == null
        ? AppLocaleKey.captureMeter
        : needsReading &&
              !RegExp(r'^\d+(\.\d+)?$')
                  .hasMatch(Validators.digits(reading.text))
        ? AppLocaleKey.missingReading
        : null;
    setState(() => validation = key);
    if (key != null) return;
    await NavigatorMethods.whileLoading(
      () => cubit.submit(
        FuelDraft(
          vehicleId!,
          driverId!,
          fuelId!,
          q!,
          shortOrder: widget.scan.shortOrder,
        ),
      ),
    );
    if (!mounted) return;
    final order = cubit.state.create.data;
    if (order != null) {
      NavigatorMethods.pushReplacementNamed(
        RoutesName.orderDetails,
        arguments: order,
      );
    }
  }

  @override
  Widget build(BuildContext c) {
    final state = c.watch<CreateFuelCubit>().state;
    final problem = state.create.error ?? state.meter.error;
    return Scaffold(
      appBar: CustomAppBar(c, titleText: AppLocaleKey.createOrder.tr()),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(20.r),
          children: [
            VehicleSelection(
              scan: widget.scan,
              driver: driver,
              fuel: fuel,
              balance: balance,
              remainingLitres: remainingLitres,
              onDriver: (d) => setState(() => driver = d),
              onFuel: (f) => setState(() => fuel = f),
            ),
            Gap(14.h),
            FuelAmountSection(
              byLitres: byLitres,
              controller: amount,
              price: price,
              quote: quote,
              changeValue: (_) => setState(() {}),
              changeUnit: (v) {
                final q = quote;
                setState(() {
                  byLitres = v;
                  amount.text = q == null
                      ? ''
                      : v
                      ? q.quantity
                      : q.total;
                });
              },
            ),
            if (needsImage || needsReading)
              Text(AppLocaleKey.meterContract.tr()),
            if (needsImage)
              OutlinedButton.icon(
                icon: const Icon(Icons.camera_alt_outlined),
                onPressed: state.busy ? null : meter,
                label: Text(AppLocaleKey.captureMeter.tr()),
              ),
            if (needsReading && !needsImage)
              CustomFormField(
                label: AppLocaleKey.reading.tr(),
                controller: reading,
                keyboardType: TextInputType.number,
              ),
            if (state.meter.data case final value?)
              Text('${AppLocaleKey.reading.tr()} · $value'),
            if (validation case final key?) Text(key.tr()),
            if (problem != null)
              Text(
                problem.serverText
                    ? problem.errMessage
                    : problem.errMessage.tr(),
              ),
            if (widget.scan.shortOrder)
              Text(AppLocaleKey.shortUnconfirmed.tr()),
            Gap(16.h),
            if (state.review) ...[
              Text(AppLocaleKey.checkOrders.tr()),
              CustomButton(
                label: AppLocaleKey.checkResult.tr(),
                onPressed: () => NavigatorMethods.pushNamedAndRemoveUntil(
                  RoutesName.account,
                ),
              ),
            ] else
              CustomButton(
                label: AppLocaleKey.confirmOrder.tr(),
                cubitState: state.create,
                onPressed: state.busy ? null : submit,
              ),
          ],
        ),
      ),
    );
  }
}
