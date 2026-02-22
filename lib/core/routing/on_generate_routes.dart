import 'package:flutter/material.dart';
import 'package:wrattel/core/routing/routes_name.dart';

import '../../features/home/ui/home_screen.dart';
import '../../features/layout/ui/layout_screen.dart';


Route<dynamic>? onGenerateRoutes(RouteSettings settings) {
  switch (settings.name) {
    case RoutesName.layoutScreen:
      return MaterialPageRoute(builder: (_) => LayoutScreen());
    case RoutesName.homeScreen:
      return MaterialPageRoute(builder: (_) => HomeScreen());
       case RoutesName.teacherScreen:
      return MaterialPageRoute(builder: (_) => HomeScreen());
    default:
      return null;
  }
}