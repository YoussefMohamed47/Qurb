import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/di/di.dart';
import 'package:qurb/core/routing/routes.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/adhan/presentation/cubit/adhan_cubit.dart';
import 'package:qurb/features/adhan/presentation/pages/adhan_page.dart';
import 'package:qurb/features/adhkar/presentation/cubit/reading_cubit.dart';
import 'package:qurb/features/adhkar/presentation/pages/reading_page.dart';
import 'package:qurb/features/hadith/presentation/pages/hadith_page.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_state.dart';
import 'package:qurb/features/prayer/presentation/pages/now_bar_status_page.dart';
import 'package:qurb/features/prayer/presentation/pages/settings_page.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';
import 'package:qurb/features/quran/presentation/cubit/bookmarks_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/search_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_cubit.dart';
import 'package:qurb/features/quran/presentation/pages/mushaf_page.dart';
import 'package:qurb/features/quran/presentation/pages/quran_search_page.dart';
import 'package:qurb/features/widgets/presentation/cubit/widget_edit_cubit.dart';
import 'package:qurb/features/widgets/presentation/pages/widget_edit_page.dart';
import 'package:qurb/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Amiri', 'IBMPlexSansArabic']) {
      final text = await rootBundle.loadString('assets/fonts/$font-OFL.txt');
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
  setUpDependencies();
  runApp(
    BlocProvider(
      create: (_) => getIt<NowBarCubit>()..load(),
      child: const QurbApp(),
    ),
  );
}

class QurbApp extends StatefulWidget {
  const QurbApp({super.key});

  @override
  State<QurbApp> createState() => _QurbAppState();
}

class _QurbAppState extends State<QurbApp> {
  late final AppLifecycleListener _lifecycle;
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    // Permission dialogs and settings screens change the status outside the app.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        context.read<NowBarCubit>().load();
        _startRefresh();
      },
      onPause: () => _refresh?.cancel(),
    );
    _startRefresh();
  }

  /// While the app is open, the bars move and the adhan state ends without any event from Kotlin.
  void _startRefresh() {
    _refresh?.cancel();
    _refresh = Timer.periodic(
      const Duration(minutes: 1),
      (_) => context.read<NowBarCubit>().load(),
    );
  }

  @override
  void dispose() {
    _refresh?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<NowBarCubit, NowBarState, Prayer?>(
      selector: (state) =>
          state.status?.prayer?.current ?? state.status?.prayer?.next,
      builder: (context, prayer) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme((prayer ?? Prayer.isha).color),
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: HomeShell(prayer: prayer ?? Prayer.isha),
        routes: {
          Routes.settings: (_) => const SettingsPage(),
          Routes.nowBarStatus: (_) => const NowBarStatusPage(),
          Routes.adhan: (_) => BlocProvider(
            create: (_) => getIt<AdhanCubit>()..load(),
            child: const AdhanPage(),
          ),
          Routes.widgets: (_) => BlocProvider(
            create: (_) => getIt<WidgetEditCubit>()..load(),
            child: const WidgetEditPage(),
          ),
          Routes.hadith: (context) => HadithPage(
            ModalRoute.of(context)!.settings.arguments! as HadithArguments,
          ),
          // The list of the surahs under it shows the same place.
          Routes.mushaf: (context) => MultiBlocProvider(
            providers: [
              BlocProvider.value(
                value:
                    ModalRoute.of(context)!.settings.arguments! as MushafCubit,
              ),
              BlocProvider.value(value: getIt<TafsirCubit>()),
              BlocProvider.value(value: getIt<BookmarksCubit>()),
            ],
            child: const MushafReadingPage(),
          ),
          Routes.quranSearch: (context) => MultiBlocProvider(
            providers: [
              BlocProvider.value(
                value:
                    ModalRoute.of(context)!.settings.arguments! as MushafCubit,
              ),
              BlocProvider(create: (_) => getIt<SearchCubit>()),
            ],
            child: const QuranSearchPage(),
          ),
          Routes.reading: (context) {
            final arguments =
                ModalRoute.of(context)!.settings.arguments! as ReadingArguments;
            return BlocProvider(
              create: (_) => ReadingCubit(
                saveProgress: getIt(),
                reading: arguments.reading,
                done: arguments.done,
              ),
              child: const ReadingPage(),
            );
          },
        },
      ),
    );
  }
}
