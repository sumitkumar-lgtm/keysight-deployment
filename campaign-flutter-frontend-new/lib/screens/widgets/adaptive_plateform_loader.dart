import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AdaptivePlatformLoader extends StatelessWidget {
  const AdaptivePlatformLoader({
    super.key,
    this.color,
    this.height,
    this.width,
  });
  final Color? color;
  final double? height;
  final double? width;
  @override
  Widget build(final BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Center(
        child: defaultTargetPlatform == TargetPlatform.iOS
            ? Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: CupertinoActivityIndicator(
                  color: color,
                ),
              )
            : CircularProgressIndicator(
                color: color ?? Colors.grey,
              ),
      ),
    );
  }
}
