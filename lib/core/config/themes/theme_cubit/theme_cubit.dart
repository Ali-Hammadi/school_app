import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:tfouki/core/config/themes/app_theme.dart';
import 'package:tfouki/core/config/themes/theme_cache_helper.dart';

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  final ThemeCacheHelper _themeCacheHelper;
  ThemeCubit(this._themeCacheHelper)
    : super(
        ThemeState(
          themeData: appThemeData[AppTheme.light]!,
          appTheme: AppTheme.light,
        ),
      );

  /// تحميل الثيم المخزن عند تشغيل التطبيق
  Future<void> loadTheme() async {
    final cachedIndex = await _themeCacheHelper.getCachedThemeIndex();
    final appTheme = AppTheme.values[cachedIndex];
    emit(ThemeState(themeData: appThemeData[appTheme]!, appTheme: appTheme));
  }

  /// تغيير الثيم بين Light و Dark
  Future<void> toggleTheme() async {
    final newTheme = state.appTheme == AppTheme.light
        ? AppTheme.dark
        : AppTheme.light;
    await _themeCacheHelper.cacheThemeIndex(newTheme.index);
    emit(ThemeState(themeData: appThemeData[newTheme]!, appTheme: newTheme));
  }

  /// تغيير الثيم بناء على اختيار المستخدم
  Future<void> changeTheme(AppTheme theme) async {
    await _themeCacheHelper.cacheThemeIndex(theme.index);
    emit(ThemeState(themeData: appThemeData[theme]!, appTheme: theme));
  }
}
