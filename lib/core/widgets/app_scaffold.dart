import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({required this.child, this.maxWidth = 720, super.key});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: 24.w.clamp(20.0, 40.0),
              vertical: 28.h.clamp(20.0, 40.0),
            ),
            children: [child],
          ),
        ),
      ),
    ),
  );
}
