import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/responsive_page.dart';
import '../../../shared/widgets/section_header.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_gate.dart';

class AdminContentView extends ConsumerWidget {
  const AdminContentView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banners = ref.watch(adminBannersProvider);
    final sections = ref.watch(adminFeaturedSectionsProvider);

    return AdminGate(
      child: Scaffold(
        appBar: AppBar(title: const Text('Content Management')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showBannerDialog(context, ref),
          icon: const Icon(Icons.add_photo_alternate_rounded),
          label: const Text('Banner'),
        ),
        body: ListView(
          children: [
            ResponsivePage(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Banners',
                    subtitle: 'Manage first-screen editorial modules.',
                  ),
                  const SizedBox(height: 12),
                  AsyncValueView(
                    value: banners,
                    isEmpty: (items) => items.isEmpty,
                    data: (items) => Column(
                      children: [
                        for (final banner in items)
                          Card(
                            child: ListTile(
                              leading: Switch(
                                value: banner.isVisible,
                                onChanged: (value) async {
                                  await ref
                                      .read(contentRepositoryProvider)
                                      .updateBanner(banner.id, {
                                        'is_visible': value,
                                      });
                                  ref.invalidate(adminBannersProvider);
                                },
                              ),
                              title: Text(banner.title),
                              subtitle: Text(banner.subtitle ?? 'No subtitle'),
                              trailing: IconButton(
                                tooltip: 'Delete banner',
                                icon: const Icon(Icons.delete_rounded),
                                onPressed: () async {
                                  await ref
                                      .read(contentRepositoryProvider)
                                      .deleteBanner(banner.id);
                                  ref.invalidate(adminBannersProvider);
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  const SectionHeader(
                    title: 'Featured Sections',
                    subtitle:
                        'Toggle editorial rows used by the app home surface.',
                  ),
                  const SizedBox(height: 12),
                  AsyncValueView(
                    value: sections,
                    isEmpty: (items) => items.isEmpty,
                    data: (items) => Column(
                      children: [
                        for (final section in items)
                          Card(
                            child: SwitchListTile(
                              value: section.isVisible,
                              onChanged: (value) async {
                                await ref
                                    .read(contentRepositoryProvider)
                                    .updateFeaturedSectionVisibility(
                                      section.id,
                                      value,
                                    );
                                ref.invalidate(adminFeaturedSectionsProvider);
                              },
                              title: Text(section.title),
                              subtitle: Text(section.contentType),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showBannerDialog(BuildContext context, WidgetRef ref) async {
    final title = TextEditingController();
    final subtitle = TextEditingController();
    final imageUrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New Banner'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: subtitle,
                decoration: const InputDecoration(labelText: 'Subtitle'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: imageUrl,
                decoration: const InputDecoration(labelText: 'Image URL'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (title.text.trim().isEmpty) return;
                await ref.read(contentRepositoryProvider).createBanner({
                  'title': title.text.trim(),
                  'subtitle': subtitle.text.trim().isEmpty
                      ? null
                      : subtitle.text.trim(),
                  'image_url': imageUrl.text.trim().isEmpty
                      ? null
                      : imageUrl.text.trim(),
                  'is_visible': true,
                });
                ref.invalidate(adminBannersProvider);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    title.dispose();
    subtitle.dispose();
    imageUrl.dispose();
  }
}
