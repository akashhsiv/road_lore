import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CinematicImage extends StatelessWidget {
  const CinematicImage({
    this.imageUrl,
    this.height = 220,
    this.width,
    this.icon = Icons.landscape,
    this.child,
    super.key,
  });

  final String? imageUrl;
  final double height;
  final double? width;
  final IconData icon;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: height,
        width: width ?? double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasImage)
              CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => _GradientPlaceholder(icon: icon),
                errorWidget: (context, url, error) =>
                    _GradientPlaceholder(icon: icon),
              )
            else
              _GradientPlaceholder(icon: icon),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.05),
                    Colors.black.withValues(alpha: 0.68),
                  ],
                ),
              ),
            ),
            ?child,
            Positioned(
              right: 12,
              bottom: 10,
              child: Text(
                'RoadLore visual',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientPlaceholder extends StatelessWidget {
  const _GradientPlaceholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.86),
            theme.colorScheme.secondary.withValues(alpha: 0.72),
            theme.colorScheme.surfaceContainerHighest,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 58,
          color: Colors.white.withValues(alpha: 0.72),
        ),
      ),
    );
  }
}
