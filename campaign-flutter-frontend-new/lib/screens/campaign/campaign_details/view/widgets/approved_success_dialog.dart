import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

void showApprovedSuccessDialog(
  final BuildContext context,
  final String status,
  final String? parentProgram,
  final String? tacticSubType,
) async {
  await showDialog(
    barrierDismissible: false,
    context: context,
    builder: (final context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          width: context.screenWidth * 0.35,
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                status == Status.rejected.status
                    ? AssetsPaths.cancelRedCircleIconSvg
                    : AssetsPaths.checkInGreenCircleIconSvg,
                height: 70,
                width: 70,
              ),
              const SizedBox(height: 20),
              Text(
                'Request ${status == Status.rejected.status ? AppStrrings.rejected : AppStrrings.approved}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff30323A),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              if (status == Status.approved.status)
                RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xff30323A),
                    ),
                    children: [
                      TextSpan(
                        text: AppStrrings.thisCampaignDetailsWillGetSavedIn,
                      ),
                      TextSpan(
                        text: AppStrrings.eloqua,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              if (status == Status.rejected.status)
                RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xff30323A),
                    ),
                    children: [
                      TextSpan(
                        text: AppStrrings.campaignRejectedSuccess,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              InkWell(
                onTap: () async {
                  await AutoRouter.of(context).push(
                    CampaignNameRoute(
                      parentProgram: parentProgram,
                      // status: widget.status,
                      tacticSubType: tacticSubType,
                    ),
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xff212121),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    AppStrrings.continueText,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
