import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../../config/app_controller/app_controller_cubit.dart';
import '../../../modules/pages/audio_player/controller/audio_player_cubit.dart';
import '../../connection/implementation/dio_consumer.dart';
import '../../connection/implementation/network_info_impl.dart';
import '../../connection/interfaces/api_consumer.dart';
import '../../connection/interfaces/network_info.dart';
import '../../repository/audio_download/audio_download_repository.dart';
import '../../repository/azkar/azkar_repository_impl.dart';
import '../../repository/azkar/azkar_audio_repository.dart';
import '../../repository/hadith_cache/hadith_cache_repository.dart';
import '../../repository/hadiths_details/hadiths_details_repository_impl.dart';
import '../../repository/mushaf/mushaf_page_repository.dart';
import '../../repository/quran_head_line/quran_impl.dart';
import '../../repository/tafsir/tafsir_repository.dart';
import '../../services/download/storage_paths.dart';

final sl = GetIt.instance;

/// Registers app dependencies. Requires `PreferenceUtils.init()` first
/// (the [AppControllerCubit] reads the saved theme when first resolved).
Future<void> serviceLocator() async {
  await AppStorage.init();

  // Connection
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl<Connectivity>()),
  );
  sl.registerLazySingleton<Dio>(() => Dio());
  sl.registerLazySingleton<ApiConsumer>(() => DioConsumer(client: sl<Dio>()));

  // App controller
  sl.registerLazySingleton<AppControllerCubit>(() => AppControllerCubit());

  // Full-surah recitation, kept alive across screens.
  sl.registerLazySingleton<AudioPlayerCubit>(() => AudioPlayerCubit());

  // Repositories
  sl.registerLazySingleton<HadithsDetailsRepositoryImpl>(
    () => HadithsDetailsRepositoryImpl(dio: sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<AzkarRepositoryImpl>(
    () => AzkarRepositoryImpl(dio: sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<TafsirRepository>(() => TafsirRepository());
  sl.registerLazySingleton<AzkarAudioRepository>(() => AzkarAudioRepository());
  sl.registerLazySingleton<QuranImpl>(
    () => QuranImpl(dio: sl<ApiConsumer>(), tafsir: sl<TafsirRepository>()),
  );
  sl.registerLazySingleton<HadithCacheRepository>(
    () => HadithCacheRepository(remote: sl<HadithsDetailsRepositoryImpl>()),
  );
  sl.registerLazySingleton<MushafPageRepository>(() => MushafPageRepository());
  sl.registerLazySingleton<AudioDownloadRepository>(
    () => AudioDownloadRepository(),
  );
}
