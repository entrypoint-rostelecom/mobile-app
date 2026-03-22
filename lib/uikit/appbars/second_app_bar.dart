import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/constants/rt_design_tokens.dart';
import '../../features/connectivity/bloc/connectivity_bloc.dart';
import '../banner/offline_banner.dart';

class SecondAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SecondAppBar({
    super.key,
    this.actions,
    this.useBackButton = false,
    this.title,
    this.appBarBackgroundColor,
    this.leadingBackgroundColor,
    this.subtitle,
    this.onPressed,
    this.isLoading = false,
  });

  final List<Widget>? actions;
  final bool useBackButton;
  final String? title;
  final Color? appBarBackgroundColor;
  final Color? leadingBackgroundColor;
  final String? subtitle;
  final VoidCallback? onPressed;
  final bool isLoading;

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
                backgroundColor:
                    appBarBackgroundColor ??
                    Theme.of(context).appBarTheme.backgroundColor,
                automaticallyImplyLeading: false,
                actions: actions,
                leadingWidth: useBackButton ? 64 : 0,
                scrolledUnderElevation: 0,
                leading: useBackButton
                    ? Container(
                        decoration: BoxDecoration(
                          color: leadingBackgroundColor,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(RTRadius.xl),
                          ),
                        ),
                        child: IconButton(
                          iconSize: 24,
                          onPressed:
                              onPressed ?? () => context.router.maybePop(),
                          icon: Icon(
                            Icons.chevron_left,
                            color: isLoading
                                ? AppColorsExt.fill2Dis
                                : AppColorsExt.fill1,
                          ),
                        ),
                      )
                    : null,
                title: title == null
                    ? null
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title!),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              style: TextStyles.textSmall.copyWith(
                                color: isLoading
                                    ? AppColorsExt.fill2Dis
                                    : AppColorsExt.fill2,
                              ),
                            ),
                        ],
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
  Size get preferredSize => const Size.fromHeight(90);
}
