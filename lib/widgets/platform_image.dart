import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:truetruck/widgets/platform_image_stub.dart'
    if (dart.library.js_interop) 'package:truetruck/widgets/platform_image_web.dart'
    if (dart.library.html) 'package:truetruck/widgets/platform_image_web.dart'
    if (dart.library.io) 'package:truetruck/widgets/platform_image_io.dart';

class PlatformImage extends StatelessWidget {
  const PlatformImage({
    super.key,
    this.path,
    this.bytes,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String? path;
  final Uint8List? bytes;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (bytes != null) {
      return Image.memory(
        bytes!,
        width: width,
        height: height,
        fit: fit,
      );
    }

    if (path == null || path!.isEmpty) {
      return SizedBox(width: width, height: height);
    }

    return buildPlatformPathImage(
      path!,
      width: width,
      height: height,
      fit: fit,
    );
  }
}
