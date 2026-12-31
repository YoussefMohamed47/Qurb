import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/widgets/toast.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_state.dart';

/// Every "find my place" button. It shows the search, and says so when nothing was found.
class LocateButton extends StatelessWidget {
  const LocateButton({required this.label, this.style, super.key});

  final String label;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<NowBarCubit, NowBarState, bool>(
      selector: (state) => state.isLocating,
      builder: (context, isLocating) => OutlinedButton(
        style: style,
        onPressed: isLocating ? null : () => locate(context),
        child: Text(isLocating ? 'بندوّر...' : label),
      ),
    );
  }
}

/// Looks for the place, or asks for what blocks it, and says how it ended.
Future<void> locate(BuildContext context) async {
  final toast = Toast.of(context);
  final result = await context.read<NowBarCubit>().locate();
  final message = switch (result) {
    LocateResult.asked => null,
    LocateResult.updated => 'المكان اتحدّث.',
    LocateResult.unchanged => 'اتأكدنا، مكانك زي ما هو.',
    LocateResult.unnamed =>
      'المكان اتحفظ، بس مقدرناش نجيب اسم المنطقة. اتأكد من الإنترنت وجرّب تاني.',
    LocateResult.notFound =>
      'الموبايل مقدرش يحدد مكانك. افتح الخرائط لحد ما تلاقيك، وارجع جرّب تاني.',
    LocateResult.failed =>
      'حصلت مشكلة في التطبيق نفسه، مش في مكانك. اقفله وشغّله من جديد.',
  };
  if (message == null) return;
  switch (result) {
    case LocateResult.updated || LocateResult.unchanged:
      toast.success(message);
    default:
      toast.error(message);
  }
}
