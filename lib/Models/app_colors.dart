import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {

/*
  tertiaryBG: LightMode.tertiaryBG,
  tertiaryText: LightMode.tertiaryText,
  icon: LightMode.icon,

  primaryH: LightMode.primaryH,
  primarySh: LightMode.primarySh,
  onPrimary: LightMode.onPrimary,
  primaryBG: LightMode.primaryBG,
  primaryText: LightMode.primaryText,


  secondary: LightMode.secondary,
  secondaryText: LightMode.secondaryText,
  secondaryBG: LightMode.secondaryBG,

  danger: LightMode.danger,
  warning: LightMode.warning,
*/

  final Color tertiaryBG;
  final Color tertiaryText;

  final Color primaryH;
  final Color primarySh;
  final Color onPrimary;
  final Color primaryBG;
  final Color primaryText;


  final Color secondary;
  final Color secondaryText;
  final Color secondaryBG;

  final Color danger;
  final Color warning;

  final Color primary;


  final Color secondaryH;
  final Color secondarySh;
  final Color success;
  final Color successSh;
  final Color hintPrimary;
  final Color backgroundF ;


  const AppColors( {
    required this.hintPrimary,
    required this.danger,
    required this.warning,
    required this.success,
    required this.successSh,

    required this.primary,
    required this.primarySh,
    required this.secondary,
    required this.secondarySh,

    required this.primaryBG,
    required this.secondaryBG,
    required this.tertiaryBG,


    required this.primaryH,
    required this.secondaryH,

    required this.primaryText,
    required this.secondaryText,
    required this.tertiaryText,
    required this.onPrimary,
    required this.backgroundF,

  });


  @override
  ThemeExtension<AppColors> copyWith() => this;

  @override
  ThemeExtension<AppColors> lerp(ThemeExtension<AppColors>? other, double t) => this;
}