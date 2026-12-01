import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../theme/app_color.dart';

class CapturedPhoto {
  const CapturedPhoto(this.path, this.capturedAt);
  final String path;
  final DateTime capturedAt;

  Future<void> discard() async {
    try {
      await File(path).delete();
    } on FileSystemException {
      /* Camera cache may already be cleared by the OS. */
    }
  }

  // Keep the camera original intact. v2 expects a second, visibly dated image.
  Future<Uint8List> timestamped() async {
    final buffer = await ui.ImmutableBuffer.fromFilePath(path);
    final codec = await ui.instantiateImageCodecFromBuffer(
      buffer,
      targetWidth: 1280,
      allowUpscaling: false,
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    final source = frame.image;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final w = source.width.toDouble(), h = source.height.toDouble();
    canvas.drawImage(source, ui.Offset.zero, ui.Paint());
    final size = (w / 34).clamp(12.0, 42.0);
    final p =
        (ui.ParagraphBuilder(
                ui.ParagraphStyle(textDirection: ui.TextDirection.ltr),
              )
              ..pushStyle(
                ui.TextStyle(
                  color: AppColor.light,
                  fontSize: size,
                  fontFamily: 'Cairo',
                ),
              )
              ..addText(capturedAt.toUtc().toIso8601String()))
            .build()
          ..layout(ui.ParagraphConstraints(width: w));
    final padding = size * .4;
    canvas.drawRect(
      ui.Rect.fromLTWH(
        0,
        h - p.height - 2 * padding,
        w,
        p.height + 2 * padding,
      ),
      ui.Paint()..color = AppColor.ink,
    );
    canvas.drawParagraph(p, ui.Offset(padding, h - p.height - padding));
    final picture = recorder.endRecording();
    final stamped = await picture.toImage(source.width, source.height);
    try {
      final bytes = await stamped.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw const FormatException();
      return bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
    } finally {
      stamped.dispose();
      picture.dispose();
      source.dispose();
      p.dispose();
    }
  }
}
