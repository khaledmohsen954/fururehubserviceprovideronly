import 'package:camera/camera.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../locale/app_locale_key.dart';
import '../services/photo_evidence.dart';
import '../utils/navigator_methods.dart';
import 'custom_app_bar.dart';
import 'custom_button.dart';
import 'custom_loading.dart';

class CaptureScreen extends StatefulWidget {
  const CaptureScreen(this.titleKey, {super.key});
  final String titleKey;
  @override
  State<CaptureScreen> createState() => _CaptureState();
}

class _CaptureState extends State<CaptureScreen> with WidgetsBindingObserver {
  CameraController? camera;
  int revision = 0;
  bool failed = false, busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    open();
  }

  Future<void> open() async {
    final version = ++revision;
    setState(() => failed = false);
    try {
      final devices = await availableCameras();
      if (!mounted || revision != version) return;
      final device =
          devices
              .where((d) => d.lensDirection == CameraLensDirection.back)
              .firstOrNull ??
          devices.firstOrNull;
      if (device == null) throw CameraException('unavailable', '');
      final c = CameraController(
        device,
        ResolutionPreset.high,
        enableAudio: false,
      );
      camera = c;
      await c.initialize();
      if (mounted && revision == version) setState(() {});
    } on CameraException {
      if (mounted && revision == version) {
        final old = camera;
        camera = null;
        await old?.dispose();
        if (mounted && revision == version) setState(() => failed = true);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      revision++;
      final old = camera;
      camera = null;
      old?.dispose();
      if (mounted) setState(() {});
    }
    if (state == AppLifecycleState.resumed && camera == null) open();
  }

  Future<void> shoot() async {
    final c = camera;
    if (busy || c == null || !c.value.isInitialized) return;
    setState(() => busy = true);
    final captured = DateTime.now().toUtc();
    try {
      final image = await c.takePicture();
      final photo = CapturedPhoto(image.path, captured);
      if (mounted) {
        NavigatorMethods.back(photo);
      } else {
        await photo.discard();
      }
    } on CameraException {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    revision++;
    WidgetsBinding.instance.removeObserver(this);
    camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: CustomAppBar(c, titleText: widget.titleKey.tr()),
    body: SafeArea(
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: failed
                    ? Text(AppLocaleKey.allowCamera.tr())
                    : camera?.value.isInitialized == true
                    ? CameraPreview(camera!)
                    : const CustomLoading(),
              ),
            ),
            Gap(12.h),
            CustomButton(
              label: (failed ? AppLocaleKey.retry : AppLocaleKey.capture).tr(),
              onPressed: failed
                  ? () async {
                      final old = camera;
                      camera = null;
                      await old?.dispose();
                      if (mounted) open();
                    }
                  : camera?.value.isInitialized == true && !busy
                  ? shoot
                  : null,
            ),
          ],
        ),
      ),
    ),
  );
}
