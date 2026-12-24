import 'package:flutter/material.dart';
import 'package:wrattel/core/networking/internet_connection_service.dart';
import 'package:wrattel/core/widgets/app_update_dialog.dart';
import 'package:wrattel/core/widgets/no_internet_widget.dart';

class ConnectivityWrapper extends StatelessWidget {
  const ConnectivityWrapper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: InternetConnectionService().connectionChange,
      initialData: InternetConnectionService().hasConnection,
      builder: (context, snapshot) {
        final isConnected = snapshot.data ?? true;

        return Stack(
          children: [
            ForceUpdateOverlay(child: child),
            if (!isConnected)
              const Positioned.fill(
                child: NoInternetWidget(),
              ),
          ],
        );
      },
    );
  }
}
