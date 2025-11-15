// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:zign/core/base/notifier/auth_notifier.dart' as _i309;
import 'package:zign/core/network/api_helper.dart' as _i181;
import 'package:zign/core/network/api_service.dart' as _i253;
import 'package:zign/core/repository/auth/auth_repository.dart' as _i333;
import 'package:zign/core/repository/kyc/kyc_repository.dart' as _i1021;
import 'package:zign/core/repository/mail/mail_repository.dart' as _i512;
import 'package:zign/features/auth/bloc/auth_bloc.dart' as _i778;
import 'package:zign/features/email/bloc/mail_bloc.dart' as _i409;
import 'package:zign/features/kyc/bloc/kyc_bloc.dart' as _i1063;
import 'package:zign/module/dio_module.dart' as _i142;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final dioModule = _$DioModule();
    gh.lazySingleton<_i309.AuthStateNotifier>(() => _i309.AuthStateNotifier());
    gh.lazySingleton<_i361.Dio>(() => dioModule.dio());
    gh.lazySingleton<_i181.ApiHelper>(() => _i181.ApiHelper(gh<_i361.Dio>()));
    gh.factory<_i253.ApiService>(() => _i253.ApiService(gh<_i361.Dio>()));
    gh.factory<_i1021.KycRepository>(() => _i1021.KycRepository(
          gh<_i361.Dio>(),
          gh<_i181.ApiHelper>(),
        ));
    gh.factory<_i333.AuthRepository>(() => _i333.AuthRepository(
          gh<_i361.Dio>(),
          gh<_i181.ApiHelper>(),
        ));
    gh.factory<_i512.MailRepository>(() => _i512.MailRepository(
          gh<_i361.Dio>(),
          gh<_i181.ApiHelper>(),
        ));
    gh.factory<_i778.AuthBloc>(() => _i778.AuthBloc(
          gh<_i253.ApiService>(),
          gh<_i333.AuthRepository>(),
        ));
    gh.factory<_i409.MailBloc>(() => _i409.MailBloc(
          gh<_i253.ApiService>(),
          gh<_i512.MailRepository>(),
        ));
    gh.factory<_i1063.KycBloc>(() => _i1063.KycBloc(
          gh<_i253.ApiService>(),
          gh<_i1021.KycRepository>(),
        ));
    return this;
  }
}

class _$DioModule extends _i142.DioModule {}
