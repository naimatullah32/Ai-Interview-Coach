import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/network/api_client.dart';
import '../../features/interview/domain/entities/interview_repository.dart';
import '../../services/audio_service.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

import '../../features/interview/data/datasources/interview_remote_datasource.dart';
import '../../features/interview/data/repositories/interview_repository_impl.dart';
import '../../features/interview/presentation/bloc/interview_bloc.dart';

import '../../features/home/data/datasources/home_remote_datasource.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  /* ---------- External ---------- */
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());

  /* ---------- Core ---------- */
  sl.registerLazySingleton<ApiClient>(() => ApiClient());
  sl.registerLazySingleton<AudioService>(() => AudioService());

  /* ---------- Auth ---------- */
  sl.registerLazySingleton<AuthRemoteDataSource>(
        () => AuthRemoteDataSourceImpl(firebaseAuth: sl(), googleSignIn: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(sl()),
  );
  sl.registerFactory<AuthBloc>(() => AuthBloc(sl()));

  /* ---------- Interview ---------- */
  sl.registerLazySingleton<InterviewRemoteDataSource>(
        () => InterviewRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<InterviewRepository>(
        () => InterviewRepositoryImpl(sl()),
  );
  sl.registerFactory<InterviewBloc>(
        () => InterviewBloc(repository: sl(), audioService: sl()),
  );

  /* ---------- Home ---------- */
  sl.registerLazySingleton<HomeRemoteDataSource>(
        () => HomeRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<HomeRepository>(
        () => HomeRepositoryImpl(sl()),
  );
  sl.registerFactory<HomeBloc>(() => HomeBloc(sl()));
}