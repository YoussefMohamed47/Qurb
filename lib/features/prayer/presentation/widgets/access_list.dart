import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';

/// What the user still has to allow, each with its own button.
class AccessList extends StatelessWidget {
  const AccessList({required this.missing, super.key});

  final List<Access> missing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'عشان الـNow Bar يفضل ظاهر',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            for (final item in missing)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(fontSize: 16),
                          ),
                          Text(
                            item.reason,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () =>
                          context.read<NowBarCubit>().requestAccess(item),
                      child: const Text('سماح'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
