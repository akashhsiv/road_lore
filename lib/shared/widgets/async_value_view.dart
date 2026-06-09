import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'empty_state.dart';

class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    required this.value,
    required this.data,
    this.empty,
    this.isEmpty,
    super.key,
  });

  final AsyncValue<T> value;
  final Widget Function(T value) data;
  final Widget? empty;
  final bool Function(T value)? isEmpty;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (resolved) {
        if (isEmpty?.call(resolved) ?? false) {
          return empty ??
              const EmptyState(
                icon: Icons.travel_explore,
                title: 'Nothing here yet',
                message: 'Curated content will appear here once it is added.',
              );
        }
        return data(resolved);
      },
      error: (error, stackTrace) => EmptyState(
        icon: Icons.warning_amber_rounded,
        title: 'Something went off route',
        message: error.toString(),
      ),
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}
