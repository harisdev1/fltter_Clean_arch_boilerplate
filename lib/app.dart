import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'core/app_strings.dart';

class TasklineApp extends StatefulWidget {
  const TasklineApp({this.showInspector, super.key});
  final VoidCallback? showInspector;

  @override
  State<TasklineApp> createState() => _TasklineAppState();
}

class _TasklineAppState extends State<TasklineApp> {
  late final _auth = getIt<AuthCubit>()..restore();
  late final _refresh = AuthRefresh(_auth);
  late final _router = createRouter(_auth, _refresh, widget.showInspector);

  @override
  void dispose() {
    _router.dispose();
    _refresh.dispose();
    _auth.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _auth,
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, _) => MaterialApp.router(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(),
        routerConfig: _router,
      ),
    ),
  );
}
