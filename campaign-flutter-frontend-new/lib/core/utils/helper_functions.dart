import 'package:campaign_flutter_frontend/core/utils/enums.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

String? emailValidator(final String? value) {
  final RegExp regex = RegExp(
    r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$',
  );
  if (value == null || value.isEmpty) {
    return "Email is required";
  }
  if (value.startsWith(' ')) {
    return "Email cannot start with a space";
  }
  if (!regex.hasMatch(value)) {
    return "Invalid email";
  }

  final domain = value.split('@').last.toLowerCase();
  if (!(domain == 'keysight.com' || domain == 'non.keysight.com')) {
    return 'Only Keysight domain email addresses are allowed';
  }
  return null;
}

String? validatePassword(final String? value) {
  if (value == null || value.isEmpty) {
    return 'Password is required';
  }

  if (value.length < 6) {
    return 'Password must be at least 6 characters';
  }

  if (value.length >= 20) {
    return "Password must be less than 20 characters";
  }

  if (!RegExp(r'[A-Z]').hasMatch(value)) {
    return 'Include at least one uppercase letter';
  }

  if (!RegExp(r'[a-z]').hasMatch(value)) {
    return 'Include at least one lowercase letter';
  }

  if (!RegExp(r'[0-9]').hasMatch(value)) {
    return 'Include at least one number';
  }

  if (!RegExp(r'[!@#\$&*~%^(),.?":{}|<>]').hasMatch(value)) {
    return 'Include at least one special character';
  }

  if (RegExp(r'\s').hasMatch(value)) {
    return 'Spaces are not allowed';
  }

  return null; // Valid password
}

void showLoaderDialog(final BuildContext context) async {
  await showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor:
        Colors.black.withValues(alpha: 0.3), // semi-transparent background
    builder: (final BuildContext context) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    },
  );
}

bool matchesQuery(final String eventName, final String query) {
  // Normalize event name and query: lowercase
  final normalizedEvent = eventName.toLowerCase();
  final normalizedQuery = query.toLowerCase();

  // Split event name into tokens using common delimiters
  final eventTokens = normalizedEvent.split(RegExp(r'[\s\-_.]+'));

  // Split query into tokens: replace _/- with space, then split
  final queryTokens =
      normalizedQuery.replaceAll(RegExp(r'[_\-]+'), ' ').split(RegExp(r'\s+'));

  // Condition 1: All query tokens must be found in event tokens (partial match allowed)
  final tokenMatch = queryTokens.every(
    (final qToken) =>
        eventTokens.any((final eToken) => eToken.contains(qToken)),
  );

  // Condition 2: Check if raw query (joined) is in the event name with delimiters removed
  final eventStripped = normalizedEvent.replaceAll(RegExp(r'[\s\-_.]+'), '');
  final queryStripped = normalizedQuery.replaceAll(RegExp(r'[\s\-_.]+'), '');
  final rawMatch = eventStripped.contains(queryStripped);

  return tokenMatch || rawMatch;
}

String changeSpacesToHyphens(final String input) {
  return input.replaceAll(RegExp(r'\s+'), '-');
}

String generateCampaignNames({
  required final List<String> formValues,
}) {
  if (formValues.length < 4) {
    throw ArgumentError("At least 4 form values are required");
  }

  /// Parent Program Name
  String eloquaCampaign = formValues[0];
  for (int i = 1; i < formValues.length; i++) {
    String value = formValues[i].trim();
    if (i == 3) {
      value = changeSpacesToHyphens(value);
    }
    if (value.isNotEmpty) {
      eloquaCampaign += "_$value";
    }
  }
  final String eloquaCampaignOutput = eloquaCampaign.toUpperCase();
  return eloquaCampaignOutput;
}

Future<void> showExitConfirmationDialog(
  final BuildContext context,
  final VoidCallback onExit,
  final VoidCallback onCancel,
) async {
  await showDialog(
    context: context,
    builder: (final BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        contentPadding: const EdgeInsets.all(24),
        title: const Text("Discard Changes?"),
        content: const Text(
          "Are you sure you want to go back and discard the details?",
        ),
        actions: [
          Row(
            children: [
              BuildButton(
                text: "No",
                width: 100,
                textColor: Colors.black,
                bgColor: Colors.white,
                onPressed: onCancel,
              ),
              const Spacer(),
              BuildButton(
                text: "Yes",
                width: 100,
                onPressed: onExit,
              ),
            ],
          ),
        ],
      );
    },
  );
}

String getFiscalYear() {
  final month = DateTime.now().month;
  var year = DateTime.now().year;
  if (month >= 11) {
    year++;
  }
  return 'FY${year.toString().substring(2)}';
}

String generateShortName(
  final String input1,
  final String input2, {
  final int maxLength = 28,
}) {
  String clean(final String cleanInput) {
    // Remove brackets and punctuation, and split into words
    final String input =
        cleanInput.toLowerCase().replaceAll(RegExp(r'[^\w\s-]'), '');
    final List<String> parts = input.split(RegExp(r'[\s-]+'));

    // Return the most relevant short keyword (first or last)
    if (parts.length == 1) return parts.first;
    return parts.first.length <= 4 ? parts.last : parts.first;
  }

  String part1 = clean(input1);
  String part2 = clean(input2);

  // Join with hyphen
  String result = "$part1-$part2";

  // Truncate if longer than 28 chars
  if (result.length > maxLength) {
    // Trim both parts equally to try fit in 28
    final int maxLen = maxLength > 20 ? 13 : 2;
    part1 = part1.length > maxLen ? part1.substring(0, maxLen) : part1;
    part2 = part2.length > maxLen ? part2.substring(0, maxLen) : part2;
    result = "$part1-$part2";

    // Final trim if still over
    if (result.length > maxLength) {
      result = result.substring(0, maxLength);
    }
  }

  return result;
}

Status getStatus(final String? status) {
  if (status == "accepted") return Status.approved;
  if (status == "in-review") return Status.inReview;
  if (status == "draft") return Status.draft;
  if (status == "rejected") return Status.rejected;
  if (status == "all") return Status.all;
  // Default case if status doesn't match any known value
  return Status.all;
}

String? formatUtcToLocalTime(
  final String utcTimeString, {
  final bool use24HourFormat = false,
}) {
  try {
    // Parse the input string
    final DateTime utcDateTime = DateTime.parse(utcTimeString);

    // Convert to local time
    final DateTime localDateTime = utcDateTime.toLocal();

    // Choose the format
    final DateFormat formatter = use24HourFormat
        ? DateFormat.Hm() // e.g., "14:00"
        : DateFormat.jm(); // e.g., "2:00 PM"

    // Return formatted string
    return formatter.format(localDateTime);
  } on Exception catch (_) {
    // Handle any parsing errors
    return "--";
  }
}

void showToast({
  final String? msg,
  final String? webBgColor,
  final Color? textColor,
  final Toast? toastLength,
}) async {
  if (msg == null || msg.isEmpty) return;
  await Fluttertoast.showToast(
    msg: msg,
    webBgColor: webBgColor ?? "linear-gradient(to right, #28a745, #28a745)",
    textColor: textColor,
    toastLength: toastLength,
  );
}

Future<void> openUrl() async {
  const String url = "https://www.thewitslab.com/";
  final uri = Uri.parse(url);
  if (!await launchUrl(
    uri,
    mode: LaunchMode.platformDefault, // works everywhere
    webOnlyWindowName: '_blank', // opens new tab on web
  )) {
    throw Exception('Could not launch $url');
  }
}

Future<void> openUrls(final Uri uri) async {
  if (!await launchUrl(
    uri,
    mode: LaunchMode.platformDefault, // works everywhere
    webOnlyWindowName: '_blank', // opens new tab on web
  )) {
    throw Exception('Could not launch $uri');
  }
}

String replaceNth(
  final String text,
  final String pattern,
  final String replacement,
  final int n,
) {
  int count = 0;
  return text.replaceAllMapped(RegExp(RegExp.escape(pattern)), (final match) {
    count++;
    return count == n ? replacement : match.group(0)!;
  });
}
