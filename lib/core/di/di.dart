import 'package:get_it/get_it.dart';
import 'package:qurb/features/prayer/data/now_bar_data_source.dart';
import 'package:qurb/features/prayer/data/now_bar_repository_impl.dart';
import 'package:qurb/features/prayer/domain/now_bar_repository.dart';
import 'package:qurb/features/prayer/domain/now_bar_use_cases.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';

final getIt = GetIt.instance;

void setUpDependencies() {
  getIt
    ..registerLazySingleton(NowBarDataSource.new)
    ..registerLazySingleton<NowBarRepository>(
      () => NowBarRepositoryImpl(getIt()),
    )
    ..registerFactory(() => GetNowBarStatusUseCase(getIt()))
    ..registerFactory(() => WatchNowBarChangesUseCase(getIt()))
    ..registerFactory(() => SetVariantUseCase(getIt()))
    ..registerFactory(() => SetMethodUseCase(getIt()))
    ..registerFactory(() => SetOffsetUseCase(getIt()))
    ..registerFactory(() => RequestAccessUseCase(getIt()))
    ..registerFactory(() => CheckLocationUseCase(getIt()))
    ..registerFactory(() => OpenPromotionSettingsUseCase(getIt()))
    ..registerFactory(
      () => NowBarCubit(
        getStatus: getIt(),
        watchChanges: getIt(),
        setVariant: getIt(),
        setMethod: getIt(),
        setOffset: getIt(),
        requestAccess: getIt(),
        checkLocation: getIt(),
        openPromotionSettings: getIt(),
      ),
    );
}
