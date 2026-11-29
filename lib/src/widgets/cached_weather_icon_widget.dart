import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CachedWeatherIconWidget extends StatelessWidget {
  const CachedWeatherIconWidget({
    required this.url,
    this.width,
    this.height,
    super.key,
  });

  final String url;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File>(
      future: DefaultCacheManager().getSingleFile(url),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasData && snapshot.data != null) {
            return SvgPicture.file(
              snapshot.data!,
              width: width,
              height: height,
            );
          } else {
            return Icon(
              Icons.image_not_supported,
              color: Colors.white70,
              size: width ?? 24,
            );
          }
        }
        return SizedBox(
          width: width ?? 24,
          height: height ?? 24,
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }
}
