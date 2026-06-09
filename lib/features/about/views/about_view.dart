import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../shared/widgets/cinematic_image.dart';
import '../../../shared/widgets/responsive_page.dart';
import '../../../shared/widgets/section_header.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('About RoadLore')),
      body: ListView(
        children: [
          ResponsivePage(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CinematicImage(
                  height: 350,
                  icon: Icons.landscape_rounded,
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'RoadLore',
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'A travel intelligence platform for roads with soul.',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.04),
                const SizedBox(height: 26),
                const SectionHeader(
                  title: 'Our Story',
                  subtitle:
                      'RoadLore exists for travelers who believe the route matters as much as the destination.',
                ),
                const SizedBox(height: 14),
                const Text(
                  'We collect road knowledge from explorers, riders, drivers, and locals, then turn it into curated routes, meaningful detours, food stops, safe stays, and field-tested travel notes.',
                ),
                const SizedBox(height: 24),
                const _AboutStats(),
                const SizedBox(height: 26),
                const _AboutCard(
                  icon: Icons.flag_rounded,
                  title: 'Mission',
                  body:
                      'Help travelers discover scenic roads, hidden places, and richer route choices with human curation layered over maps.',
                ),
                const SizedBox(height: 12),
                const _AboutCard(
                  icon: Icons.visibility_rounded,
                  title: 'Vision',
                  body:
                      'Become the trusted atlas for meaningful road exploration across regions, cultures, seasons, and travel styles.',
                ),
                const SizedBox(height: 12),
                const _AboutCard(
                  icon: Icons.route_rounded,
                  title: 'Explore Beyond Highways',
                  body:
                      'Fastest is not always finest. RoadLore highlights roads that reveal viewpoints, villages, craft, food, weather, and stories.',
                ),
                const SizedBox(height: 12),
                const _AboutCard(
                  icon: Icons.groups_rounded,
                  title: 'Crafted by Travelers',
                  body:
                      'Every route is shaped around practical travel judgment: beauty, safety, stops, pacing, seasonality, and local character.',
                ),
                const SizedBox(height: 26),
                const SectionHeader(
                  title: 'Why Choose RoadLore',
                  subtitle:
                      'Curated travel intelligence for explorers who want roads with context.',
                ),
                const SizedBox(height: 14),
                const Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _Pill(text: 'Scenic route support'),
                    _Pill(text: 'Hidden local experiences'),
                    _Pill(text: 'Curated food and stays'),
                    _Pill(text: 'Map-first exploration'),
                    _Pill(text: 'Admin realtime updates'),
                    _Pill(text: 'Future Google Maps ready'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutStats extends StatelessWidget {
  const _AboutStats();

  @override
  Widget build(BuildContext context) {
    const stats = [
      ('Routes', 'curated by travelers'),
      ('Places', 'mapped with context'),
      ('Stories', 'beyond highways'),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final stat in stats)
          SizedBox(
            width: 170,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stat.$1,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(stat.$2),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.secondary.withValues(
                alpha: 0.14,
              ),
              foregroundColor: theme.colorScheme.secondary,
              child: Icon(icon),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const Icon(Icons.check_circle_rounded, size: 16),
      label: Text(text),
    );
  }
}
