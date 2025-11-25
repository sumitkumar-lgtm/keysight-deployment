import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:campaign_flutter_frontend/core/utils/utils.dart';

class CustomPopupMenu extends StatefulWidget {
  const CustomPopupMenu({
    super.key,
    required this.options,
    required this.selectedMap,
    required this.onOptionsConfirmed,
    required this.prefsKey,
    this.title = "Manage Lanes View",
  });

  final List<dynamic> options;
  final Map<dynamic, bool> selectedMap;
  final String prefsKey;
  final Function(dynamic) onOptionsConfirmed;
  final String title;

  @override
  State<CustomPopupMenu> createState() => _CustomPopupMenuState();
}

class _CustomPopupMenuState extends State<CustomPopupMenu> {
  final GlobalKey iconKey = GlobalKey();
  late Map<dynamic, bool> tempSelection;
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    tempSelection = Map.of(widget.selectedMap);
  }

  Future<void> _savePreferences() async {
    final selected = tempSelection.entries
        .where((final entry) => entry.value)
        .map((final entry) => entry.key.toString())
        .join(',');

    await secureStorage.write(key: widget.prefsKey, value: selected);
  }

  void showCustomMenu() async {
    tempSelection = Map.of(widget.selectedMap);

    final contextForIcon = iconKey.currentContext;
    if (contextForIcon == null) return; // widget not built yet

    final renderObject = contextForIcon.findRenderObject();
    if (renderObject is! RenderBox) return; // not ready or not a RenderBox

    final renderBox = renderObject;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    final confirmed = await showMenu<bool>(
      context: context,
      position: RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + size.height,
        offset.dx + size.width,
        offset.dy,
      ),
      constraints: const BoxConstraints(minWidth: 150, maxWidth: 200),
      items: [
        PopupMenuItem(
          enabled: false,
          child: StatefulBuilder(
            builder: (final context, final setStateInside) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0, bottom: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  ...widget.options.map((final option) {
                    final String optionKey = option.label;
                    final isChecked = tempSelection[optionKey] ?? false;

                    return Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setStateInside(() {
                              tempSelection[optionKey] = !isChecked;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(top: 5.0, bottom: 5),
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  (tempSelection[optionKey] ?? false)
                                      ? AssetsPaths.checkedIcon
                                      : AssetsPaths.uncheckedIcon,
                                  height: 18,
                                  width: 18,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    option.label,
                                    style: TextStyle(
                                      color: isChecked
                                          ? Colors.black
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(
                          color: Colors.grey,
                          height: 1,
                          thickness: 0.5,
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        style: ButtonStyle(
                          overlayColor: WidgetStateProperty.all(
                            const Color.fromARGB(255, 231, 231, 231),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context, false);
                        },
                        child: const Text(
                          AppStrrings.cancel,
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton(
                        style: ButtonStyle(
                          overlayColor: WidgetStateProperty.all(
                            const Color.fromARGB(255, 231, 231, 231),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context, true);
                        },
                        child: const Text(
                          AppStrrings.ok,
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );

    if (confirmed == true) {
      await _savePreferences();
      if (!mounted) return;

      for (final entry in tempSelection.entries) {
        if (widget.selectedMap[entry.key] != entry.value) {
          widget.onOptionsConfirmed(entry.key);
        }
      }
    }
  }

  @override
  Widget build(final BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        key: iconKey,
        onTap: showCustomMenu,
        child: SvgPicture.asset(AssetsPaths.filterTableFieldsIcon),
      ),
    );
  }
}
