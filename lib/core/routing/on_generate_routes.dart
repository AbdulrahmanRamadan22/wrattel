import 'package:flutter/material.dart';
import 'package:wrattel/core/routing/routes_name.dart';

import '../../features/educational_tracks/ui/educational_tracks_screen.dart';
import '../../features/home/ui/home_screen.dart';
import '../../features/layout/ui/layout_screen.dart';

Route<dynamic>? onGenerateRoutes(RouteSettings settings) {
  switch (settings.name) {
    case RoutesName.layoutScreen:
      return MaterialPageRoute(builder: (_) => LayoutScreen());
    case RoutesName.homeScreen:
      return MaterialPageRoute(builder: (_) => HomeScreen());

    case RoutesName.educationalTracksScreen:
      return MaterialPageRoute(builder: (_) => EducationalTracksScreen());

    default:
      return null;
  }
}
