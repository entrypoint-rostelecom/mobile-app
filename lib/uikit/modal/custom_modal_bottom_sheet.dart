import 'package:flutter/material.dart';

import '../../core/constants/rt_design_tokens.dart';

Future<T?> showCustomBottomSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(RTRadius.xl)),
    ),
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.9,
    ),
    builder: (ctx) {
      return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: AnimatedPadding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          duration: const Duration(milliseconds: 100),
          child: _BottomSheetWrapper(title: title, child: child),
        ),
      );
    },
  );
}

class _BottomSheetWrapper extends StatelessWidget {
  const _BottomSheetWrapper({required this.child, required this.title});

  final Widget child;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(RTRadius.xl)),
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: EdgeInsets.only(
          left: RTSpace.s4,
          right: RTSpace.s4,
          top: RTSpace.s2,
          bottom: MediaQuery.of(context).viewPadding.bottom + RTSpace.s4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DragHandle(),
            const SizedBox(height: RTSpace.s2),
            if (title.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: RTSpace.s5),
                child: Text(title, style: Theme.of(context).textTheme.displaySmall),
              ),
            Flexible(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: SafeArea(top: false, child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DragHandle extends StatelessWidget {
  const DragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: 5,
        width: 64,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context)
                .inputDecorationTheme
                .enabledBorder!
                .borderSide
                .color,
            borderRadius: BorderRadius.circular(RTRadius.xl),
          ),
        ),
      ),
    );
  }
}
