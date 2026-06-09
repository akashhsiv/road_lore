import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/responsive_page.dart';
import '../../auth/providers/auth_providers.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentAppUserProvider);
    final profileAsync = ref.watch(currentProfileProvider);
    final isAdminAsync = ref.watch(isAdminProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        children: [
          ResponsivePage(
            child: AsyncValueView(
              value: userAsync,
              isEmpty: (user) => user == null,
              empty: _SignedOutCard(onLogin: () => context.go('/auth')),
              data: (user) {
                if (user == null) {
                  return _SignedOutCard(onLogin: () => context.go('/auth'));
                }
                final profile = profileAsync.asData?.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              child: Text(
                                (profile?.displayName ?? user.email ?? 'G')
                                    .characters
                                    .first
                                    .toUpperCase(),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile?.displayName ??
                                        (user.isGuest
                                            ? 'Guest Explorer'
                                            : 'Traveler'),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user.email ?? 'Anonymous browsing session',
                                  ),
                                  const SizedBox(height: 4),
                                  Text('Role: ${user.role}'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (isAdminAsync.asData?.value ?? false)
                      Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.admin_panel_settings_rounded,
                          ),
                          title: const Text('Admin Dashboard'),
                          subtitle: const Text(
                            'Manage routes, places, and featured content.',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.go('/admin'),
                        ),
                      ),
                    const SizedBox(height: 14),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.favorite_rounded),
                            title: const Text('Saved places and routes'),
                            subtitle: const Text(
                              'Favorites architecture is ready in Supabase.',
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.download_for_offline_rounded,
                            ),
                            title: const Text('Offline route downloads'),
                            subtitle: const Text(
                              'Download queue placeholder for the MVP.',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () async {
                        await ref
                            .read(authControllerProvider.notifier)
                            .signOut();
                        if (context.mounted) context.go('/');
                      },
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Sign Out'),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SignedOutCard extends StatelessWidget {
  const _SignedOutCard({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RoadLore Account',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Login, create an account, or continue as a guest explorer.',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onLogin,
              icon: const Icon(Icons.login_rounded),
              label: const Text('Open Auth'),
            ),
          ],
        ),
      ),
    );
  }
}
