import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/dictionary_helper.dart';
import '../../../../uikit/buttons/rt_outlined_button.dart';
import '../../domain/state/session_bloc.dart';

@RoutePage()
class PendingApprovalPage extends StatelessWidget {
  const PendingApprovalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tl('pending_approval'))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tl('pending_approval_message'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              RtOutlinedButton(
                text: context.tl('logout'),
                onPressed: () {
                  context.read<SessionBloc>().add(SessionLoggedOut());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
