import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

/// Shows an image from a (Cloudinary) URL, with an emoji placeholder.
class NetImage extends StatelessWidget {
  final String url;
  final String emoji;
  final BoxFit fit;
  const NetImage({super.key, required this.url, this.emoji = '🖼️', this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          AppTheme.accent(context).withOpacity(0.10),
          AppTheme.accent(context).withOpacity(0.25),
        ]),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 44)),
    );
    if (url.isEmpty) return fallback;

    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, __) => fallback,
      errorWidget: (_, __, ___) => fallback,
    );
  }
}