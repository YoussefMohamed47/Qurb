import 'package:get_it/get_it.dart';
import 'package:qurb/features/adhan/data/adhan_data_source.dart';
import 'package:qurb/features/adhan/data/adhan_repository_impl.dart';
import 'package:qurb/features/adhan/domain/adhan_repository.dart';
import 'package:qurb/features/adhan/domain/adhan_use_cases.dart';
import 'package:qurb/features/adhan/presentation/cubit/adhan_cubit.dart';
import 'package:qurb/features/adhkar/data/adhkar_data_source.dart';
import 'package:qurb/features/adhkar/data/adhkar_repository_impl.dart';
import 'package:qurb/features/adhkar/domain/adhkar_repository.dart';
import 'package:qurb/features/adhkar/domain/adhkar_use_cases.dart';
import 'package:qurb/features/adhkar/presentation/cubit/adhkar_cubit.dart';
import 'package:qurb/features/adhkar/presentation/cubit/reading_request_cubit.dart';
import 'package:qurb/features/hadith/data/hadith_data_source.dart';
import 'package:qurb/features/hadith/data/hadith_repository_impl.dart';
import 'package:qurb/features/hadith/domain/hadith_repository.dart';
import 'package:qurb/features/hadith/domain/hadith_use_cases.dart';
import 'package:qurb/features/hadith/presentation/cubit/hadith_cubit.dart';
import 'package:qurb/features/prayer/data/now_bar_data_source.dart';
import 'package:qurb/features/prayer/data/now_bar_repository_impl.dart';
import 'package:qurb/features/prayer/domain/now_bar_repository.dart';
import 'package:qurb/features/prayer/domain/now_bar_use_cases.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';
import 'package:qurb/features/quran/data/quran_data_source.dart';
import 'package:qurb/features/quran/data/quran_repository_impl.dart';
import 'package:qurb/features/quran/data/tafsir_data_source.dart';
import 'package:qurb/features/quran/data/tafsir_repository_impl.dart';
import 'package:qurb/features/quran/domain/quran_repository.dart';
import 'package:qurb/features/quran/domain/quran_use_cases.dart';
import 'package:qurb/features/quran/domain/tafsir_repository.dart';
import 'package:qurb/features/quran/domain/tafsir_use_cases.dart';
import 'package:qurb/features/quran/presentation/cubit/bookmarks_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/search_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_cubit.dart';
import 'package:qurb/features/widgets/data/widget_data_source.dart';
import 'package:qurb/features/widgets/data/widget_repository_impl.dart';
import 'package:qurb/features/widgets/domain/widget_repository.dart';
import 'package:qurb/features/widgets/domain/widget_use_cases.dart';
import 'package:qurb/features/widgets/presentation/cubit/widget_edit_cubit.dart';

final getIt = GetIt.instance;

void setUpDependencies() {
  getIt
    ..registerLazySingleton(NowBarDataSource.new)
    ..registerLazySingleton<NowBarRepository>(
      () => NowBarRepositoryImpl(getIt()),
    )
    ..registerFactory(() => GetNowBarStatusUseCase(getIt()))
    ..registerFactory(() => WatchNowBarChangesUseCase(getIt()))
    ..registerFactory(() => ShowAgainUseCase(getIt()))
    ..registerFactory(() => SetMethodUseCase(getIt()))
    ..registerFactory(() => SetOffsetUseCase(getIt()))
    ..registerFactory(() => SetHijriAdjustmentUseCase(getIt()))
    ..registerFactory(() => SetHiddenDatePartsUseCase(getIt()))
    ..registerFactory(() => SetHomeExtraTimesUseCase(getIt()))
    ..registerFactory(() => SetNowBarExtraTimesUseCase(getIt()))
    ..registerFactory(() => SetHourlyDhikrUseCase(getIt()))
    ..registerFactory(() => RequestAccessUseCase(getIt()))
    ..registerFactory(() => CheckLocationUseCase(getIt()))
    ..registerFactory(() => OpenQuranSourceUseCase(getIt()))
    ..registerFactory(() => OpenPromotionSettingsUseCase(getIt()))
    ..registerFactory(
      () => NowBarCubit(
        getStatus: getIt(),
        watchChanges: getIt(),
        showAgain: getIt(),
        setMethod: getIt(),
        setOffset: getIt(),
        setHijriAdjustment: getIt(),
        setHiddenDateParts: getIt(),
        setHomeExtraTimes: getIt(),
        setNowBarExtraTimes: getIt(),
        setHourlyDhikr: getIt(),
        requestAccess: getIt(),
        checkLocation: getIt(),
        openQuranSource: getIt(),
        openPromotionSettings: getIt(),
      ),
    )
    ..registerLazySingleton(WidgetDataSource.new)
    ..registerLazySingleton<WidgetRepository>(
      () => WidgetRepositoryImpl(getIt()),
    )
    ..registerFactory(() => GetWidgetsUseCase(getIt()))
    ..registerFactory(() => GetWidgetPictureUseCase(getIt()))
    ..registerFactory(() => SaveWidgetUseCase(getIt()))
    ..registerFactory(
      () => WidgetEditCubit(
        getWidgets: getIt(),
        getPicture: getIt(),
        saveWidget: getIt(),
      ),
    )
    ..registerLazySingleton(AdhanDataSource.new)
    ..registerLazySingleton<AdhanRepository>(() => AdhanRepositoryImpl(getIt()))
    ..registerFactory(() => GetAdhanSettingsUseCase(getIt()))
    ..registerFactory(() => SetAdhanOffUseCase(getIt()))
    ..registerFactory(() => SetVirtueOffUseCase(getIt()))
    ..registerFactory(() => SetExtraNoticeOffUseCase(getIt()))
    ..registerFactory(() => SetVoiceUseCase(getIt()))
    ..registerFactory(() => PreviewVoiceUseCase(getIt()))
    ..registerFactory(() => StopPreviewUseCase(getIt()))
    ..registerFactory(() => WatchPreviewEndUseCase(getIt()))
    ..registerFactory(
      () => AdhanCubit(
        getSettings: getIt(),
        setOff: getIt(),
        setVirtueOff: getIt(),
        setExtraOff: getIt(),
        setVoice: getIt(),
        preview: getIt(),
        stopPreview: getIt(),
        watchPreviewEnd: getIt(),
      ),
    )
    ..registerLazySingleton(AdhkarDataSource.new)
    ..registerLazySingleton<AdhkarRepository>(
      () => AdhkarRepositoryImpl(getIt()),
    )
    ..registerFactory(() => GetAdhkarBookUseCase(getIt()))
    ..registerFactory(() => GetAdhkarProgressUseCase(getIt()))
    ..registerFactory(() => SaveAdhkarProgressUseCase(getIt()))
    ..registerFactory(() => AdhkarCubit(getBook: getIt(), getProgress: getIt()))
    ..registerFactory(() => WatchReadingRequestsUseCase(getIt()))
    ..registerFactory(() => TakeReadingRequestUseCase(getIt()))
    ..registerFactory(
      () => ReadingRequestCubit(
        takeRequest: getIt(),
        watchRequests: getIt(),
        getBook: getIt(),
        getProgress: getIt(),
      ),
    )
    ..registerLazySingleton(HadithDataSource.new)
    ..registerLazySingleton<HadithRepository>(
      () => HadithRepositoryImpl(getIt()),
    )
    ..registerFactory(() => WatchHadithRequestsUseCase(getIt()))
    ..registerFactory(() => TakeHadithRequestUseCase(getIt()))
    ..registerFactory(() => ShareHadithUseCase(getIt()))
    ..registerFactory(
      () => HadithCubit(
        takeRequest: getIt(),
        watchRequests: getIt(),
        share: getIt(),
      ),
    )
    ..registerLazySingleton(QuranDataSource.new)
    ..registerLazySingleton<QuranRepository>(() => QuranRepositoryImpl(getIt()))
    ..registerFactory(() => GetMushafUseCase(getIt()))
    ..registerFactory(() => GetBookmarksUseCase(getIt()))
    ..registerFactory(() => SaveBookmarkUseCase(getIt()))
    ..registerFactory(() => RemoveBookmarkUseCase(getIt()))
    ..registerLazySingleton(
      () => BookmarksCubit(
        getBookmarks: getIt(),
        saveBookmark: getIt(),
        removeBookmark: getIt(),
      )..load(),
    )
    ..registerFactory(() => SearchQuranUseCase(getIt()))
    ..registerFactory(() => SearchCubit(getIt()))
    ..registerLazySingleton(TafsirDataSource.new)
    ..registerLazySingleton<TafsirRepository>(
      () => TafsirRepositoryImpl(getIt()),
    )
    ..registerFactory(() => GetTafsirUseCase(getIt()))
    ..registerFactory(() => GetInstalledTafsirsUseCase(getIt()))
    ..registerFactory(() => DownloadTafsirUseCase(getIt()))
    ..registerFactory(() => GetChosenTafsirUseCase(getIt()))
    ..registerFactory(() => SetChosenTafsirUseCase(getIt()))
    ..registerFactory(() => ShareTafsirUseCase(getIt()))
    // One for the whole app, so a download goes on when the Mushaf is closed.
    ..registerLazySingleton(
      () => TafsirCubit(
        getReadings: getIt(),
        getInstalled: getIt(),
        download: getIt(),
        getChosen: getIt(),
        setChosen: getIt(),
        share: getIt(),
      ),
    )
    ..registerFactory(() => LoadPageFontUseCase(getIt()))
    ..registerFactory(() => GetReadingPlaceUseCase(getIt()))
    ..registerFactory(() => SaveReadingPlaceUseCase(getIt()))
    ..registerFactory(() => GetMushafDarkUseCase(getIt()))
    ..registerFactory(() => SetMushafDarkUseCase(getIt()))
    ..registerFactory(() => SharePageUseCase(getIt()))
    ..registerFactory(() => GetWirdTextUseCase(getIt()))
    ..registerFactory(
      () => MushafCubit(
        getMushaf: getIt(),
        loadPageFont: getIt(),
        getPlace: getIt(),
        savePlace: getIt(),
        getDark: getIt(),
        setDark: getIt(),
        sharePage: getIt(),
        getWirdText: getIt(),
      ),
    );
}
