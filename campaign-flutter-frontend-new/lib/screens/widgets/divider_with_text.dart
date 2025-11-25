import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';

class DividerWithText extends StatelessWidget {
  const DividerWithText({super.key});

  @override
  Widget build(final BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Divider(
            color: Color.fromRGBO(223, 223, 223, 1),
            height: 1,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            AppStrrings.or,
            style: TextStyle(
              color: Color.fromRGBO(118, 118, 118, 1),
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: Color.fromRGBO(223, 223, 223, 1),
            height: 1,
          ),
        ),
      ],
    );
  }
}
