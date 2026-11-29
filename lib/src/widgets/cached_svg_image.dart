import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CachedSvgImage extends StatefulWidget {
  const CachedSvgImage({
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.errorColor = Colors.white70,
    this.errorSize = 40,
    super.key,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color errorColor;
  final double errorSize;

  @override
  State<CachedSvgImage> createState() => _CachedSvgImageState();
}

class _CachedSvgImageState extends State<CachedSvgImage> {
  static final DefaultCacheManager _cacheManager = DefaultCacheManager();

  late Future<Uint8List> _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = _loadImage();
  }

  @override
  void didUpdateWidget(covariant CachedSvgImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.imageUrl != widget.imageUrl) {
      _imageFuture = _loadImage();
    }
  }

  Future<Uint8List> _loadImage() async {
    try {
      // Procura a imagem no cache ou baixa caso ainda não exista.
      final file = await _cacheManager.getSingleFile(widget.imageUrl);

      return await file.readAsBytes();
    } catch (error) {
      // Se a internet falhar, tenta recuperar uma versão já armazenada.
      final cachedFile = await _cacheManager.getFileFromCache(widget.imageUrl);

      if (cachedFile != null) {
        return await cachedFile.file.readAsBytes();
      }

      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _imageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            width: widget.width,
            height: widget.height,
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: widget.errorColor,
                ),
              ),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return SizedBox(
            width: widget.width,
            height: widget.height,
            child: Icon(
              Icons.broken_image,
              color: widget.errorColor,
              size: widget.errorSize,
            ),
          );
        }

        return SvgPicture.memory(
          snapshot.data!,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
        );
      },
    );
  }
}
