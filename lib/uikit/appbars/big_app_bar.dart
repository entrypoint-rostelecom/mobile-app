import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/rt_design_tokens.dart';
import '../../features/connectivity/bloc/connectivity_bloc.dart';
import '../banner/offline_banner.dart';

class BigAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BigAppBar({
    super.key,
    this.actions,
    this.title,
    this.useBackButton = true,
  });

  final List<Widget>? actions;
  final String? title;
  final bool useBackButton;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityBloc, ConnectivityState>(
      builder: (context, connectivityState) {
        return PreferredSize(
          preferredSize: preferredSize,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                toolbarHeight: 50,
                titleSpacing: 0,
                elevation: 0,
                backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
                automaticallyImplyLeading: useBackButton,
                iconTheme: IconThemeData(color: AppColorsExt.fill1),
                actions: actions == null
                    ? null
                    : [
                        Padding(
                          padding: const EdgeInsets.only(right: RTSpace.s4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: actions!,
                          ),
                        ),
                      ],
                scrolledUnderElevation: 0,
                title: title == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(left: RTSpace.s5),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            title!,
                            style: Theme.of(context).textTheme.displayLarge,
                          ),
                        ),
                      ),
              ),
              if (!connectivityState.isOnline)
                const Column(children: [OfflineBanner(), SizedBox(height: 6)]),
            ],
          ),
        );
      },
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(100);
}
