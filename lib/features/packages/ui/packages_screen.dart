import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/di/dependancy_ingection.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/back_app_bar.dart';
import '../logic/packages_cubit.dart';
import 'widgets/packages_body.dart';

class PackagesScreen extends StatelessWidget {
  const PackagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<PackagesCubit>()..getPackages(),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar:BackAppBar(title: 'الباقات'),
          body:  PackagesBody(),
        ),
      ),
    );
  }
}
