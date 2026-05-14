import 'package:calc_master/app/router.dart';
import 'package:calc_master/app/theme.dart';
import 'package:flutter/material.dart';

class CalcMasterApp extends StatelessWidget {
  const CalcMasterApp({
    super.key,
    this.routerConfig,
  });

  final RouterConfig<Object>? routerConfig;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '家庭口算',
      debugShowCheckedModeBanner: false,
      theme: buildCalcMasterTheme(),
      routerConfig: routerConfig ?? buildRouter(),
    );
  }
}
