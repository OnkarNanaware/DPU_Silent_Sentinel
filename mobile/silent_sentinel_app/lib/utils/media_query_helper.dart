import 'package:flutter/material.dart';

/// Helper widget to provide MediaQuery data when it's not available in the context
class MediaQueryWrapper extends StatelessWidget {
  final Widget child;

  const MediaQueryWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQueryData.fromView(View.of(context)),
      child: child,
    );
  }
}

/// Extension to safely get MediaQuery data
extension SafeMediaQuery on BuildContext {
  MediaQueryData? get mediaQueryOrNull {
    try {
      return MediaQuery.maybeOf(this);
    } catch (e) {
      return null;
    }
  }

  MediaQueryData get safeMediaQuery {
    return mediaQueryOrNull ?? MediaQueryData.fromView(View.of(this));
  }
}
