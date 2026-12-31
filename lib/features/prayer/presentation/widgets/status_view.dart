import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_state.dart';

/// Handles loading and errors once for every page that shows the status.
class StatusView extends StatelessWidget {
  const StatusView({required this.builder, super.key});

  final Widget Function(BuildContext context, NowBarStatus status) builder;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NowBarCubit, NowBarState>(
      // Only a new failure: the last one stays in the state while the app looks for the place.
      listenWhen: (previous, current) =>
          current.failure != null &&
          current.failure != previous.failure &&
          current.status != null,
      listener: (context, _) =>
          Toast.of(context).error('ماقدرناش ننفذ ده. جرّب تاني.'),
      builder: (context, state) {
        final status = state.status;
        if (status != null) return builder(context, status);
        if (state.failure == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              const Text('ماقدرناش نقرا بيانات المواقيت.'),
              FilledButton(
                onPressed: context.read<NowBarCubit>().load,
                child: const Text('حاول تاني'),
              ),
            ],
          ),
        );
      },
    );
  }
}
