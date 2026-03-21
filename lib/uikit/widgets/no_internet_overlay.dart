import 'package:flutter/material.dart';

import '../../core/localization/dictionary_helper.dart';

class NoInternetOverlay extends StatelessWidget {
  const NoInternetOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black54,
      child: const Center(
        child: Card(
          child: Padding(padding: EdgeInsets.all(16), child: _NoInternetText()),
        ),
      ),
    );
  }
}

class _NoInternetText extends StatelessWidget {
  const _NoInternetText();

  @override
  Widget build(BuildContext context) {
    return Text(context.tl('no_internet'));
  }
}
