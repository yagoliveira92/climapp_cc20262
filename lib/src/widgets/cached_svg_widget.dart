import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CachedSvg extends StatefulWidget {
  const CachedSvg({required this.url, this.width, this.height, super.key});

  final String url;
  final double? width;
  final double? height;

  @override
  State<CachedSvg> createState() => _CachedSvgState();
}

class _CachedSvgState extends State<CachedSvg> {
  late var _file = DefaultCacheManager().getSingleFile(widget.url);

  @override
  void didUpdateWidget(CachedSvg oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _file = DefaultCacheManager().getSingleFile(widget.url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _file,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return SvgPicture.file(
            snapshot.data!,
            width: widget.width,
            height: widget.height,
          );
        }
        return SizedBox(
          width: widget.width ?? 40,
          height: widget.height ?? 40,
          child: snapshot.hasError
              ? const Icon(Icons.broken_image)
              : const CircularProgressIndicator(),
        );
      },
    );
  }
}
