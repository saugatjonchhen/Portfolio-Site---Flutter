import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import 'page_parts.dart';
import 'tappable.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Heading(message, level: 1),
            TextLink('Back to ${AppConstants.name}',
                onTap: () => context.go('/')),
          ],
        ),
      ),
    );
  }
}
