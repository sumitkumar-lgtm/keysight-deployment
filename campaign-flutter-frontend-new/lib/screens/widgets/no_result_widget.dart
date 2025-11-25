import 'package:flutter/material.dart';
import '../../core/utils/app_strrings_const.dart';
import '../../core/utils/assets_paths.dart';

class NoResultWidget extends StatelessWidget {
  const NoResultWidget({
    super.key,
  });

  @override
  Widget build(final BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Image.asset(AssetsPaths.noDataLogo),
          ),
          Text(
            AppStrrings.noResultFoundText, //  'No Results Found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            AppStrrings
                .itSeemsWeCantFindAnyResultText, //  "It seems we can't find any results.",
            style: TextStyle(fontSize: 14, color: Colors.black45),
          ),
        ],
      ),
    );
  }
}
