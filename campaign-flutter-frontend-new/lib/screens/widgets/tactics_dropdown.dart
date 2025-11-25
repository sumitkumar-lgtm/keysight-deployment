import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../core/utils/assets_paths.dart';
import '../../core/utils/helper_functions.dart';

class TacticsDropdown extends StatefulWidget {
  const TacticsDropdown({super.key, this.selectedItems, required this.tactics});
  final List<String>? selectedItems;
  final List<String> tactics;

  @override
  State<TacticsDropdown> createState() => _TacticsDropdownState();
}

class _TacticsDropdownState extends State<TacticsDropdown> {
  late final List<String> selectedItems;
  bool showContainer = false;
  late List<String> searchList = [];
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    selectedItems = widget.selectedItems ?? [];
  }

  @override
  Widget build(final BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              showContainer = !showContainer;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color.fromRGBO(245, 245, 245, 1),
              border: Border.all(color: const Color.fromRGBO(223, 223, 223, 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: const BoxConstraints(
                    maxHeight: 100, // control max height
                  ),
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          List.generate(widget.selectedItems!.length, (final index) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color.fromRGBO(255, 255, 255, 1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.selectedItems![index],
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(
                                width: 8,
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (widget.selectedItems!.length == 1) {
                                      widget.selectedItems!.clear();
                                    }
                                    if (widget.selectedItems!.isEmpty) {
                                      return;
                                    }
                                    widget.selectedItems!.remove(
                                      widget.selectedItems![index],
                                    );
                                  });
                                },
                                child: SvgPicture.asset(
                                  AssetsPaths.crossIcon,
                                  height: 14,
                                  width: 14,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    hoverColor: Colors.transparent,
                    onPressed: () {
                      setState(() {
                        showContainer = !showContainer;
                      });
                    },
                    icon: Icon(
                      showContainer
                          ? Icons.keyboard_arrow_up_outlined
                          : Icons.keyboard_arrow_down_outlined,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        showContainer
            ? Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(10),
                constraints: const BoxConstraints(maxHeight: 200),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color.fromRGBO(223, 223, 223, 1),
                  ),
                  borderRadius: BorderRadius.circular(8),
                  color: const Color.fromRGBO(255, 255, 255, 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade200,
                      spreadRadius: 1,
                      blurRadius: 1,
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextField(
                        decoration: InputDecoration(
                          hintText: AppStrrings.search,
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: Color.fromRGBO(223, 223, 223, 1),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: Color.fromRGBO(223, 223, 223, 1),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 1,
                          ),
                        ),
                        onChanged: (final query) {
                          setState(() {
                            isSearching = true;
                            searchList = widget.tactics.where((final e) {
                              return matchesQuery(e, query);
                            }).toList();
                          });
                        },
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      isSearching
                          ? searchList.isEmpty
                              ? const Text(AppStrrings.noTacticFound)
                              : ListView.builder(
                                  itemCount: searchList.length,
                                  shrinkWrap: true,
                                  itemBuilder: (final context, final index) {
                                    return Row(
                                      children: [
                                        Text(searchList[index]),
                                        const Spacer(),
                                        Checkbox(
                                          value: widget.selectedItems!
                                              .contains(searchList[index]),
                                          activeColor: Colors.black,
                                          side: const BorderSide(
                                            color: Color.fromRGBO(
                                              223,
                                              223,
                                              223,
                                              1,
                                            ),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          onChanged: (final newValue) {
                                            if (widget.selectedItems!.contains(
                                              searchList[index],
                                            )) {
                                              setState(() {
                                                widget.selectedItems!.remove(
                                                  searchList[index],
                                                );
                                              });
                                            } else {
                                              setState(() {
                                                widget.selectedItems!
                                                    .add(searchList[index]);
                                              });
                                            }
                                          },
                                        ),
                                      ],
                                    );
                                  },
                                )
                          : ListView.builder(
                              itemCount: widget.tactics.length,
                              shrinkWrap: true,
                              itemBuilder: (final context, final index) {
                                return Row(
                                  children: [
                                    Text(widget.tactics[index]),
                                    const Spacer(),
                                    Checkbox(
                                      value: widget.selectedItems!
                                          .contains(widget.tactics[index]),
                                      activeColor: Colors.black,
                                      side: const BorderSide(
                                        color: Color.fromRGBO(
                                          223,
                                          223,
                                          223,
                                          1,
                                        ),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      onChanged: (final newValue) {
                                        if (widget.selectedItems!.contains(
                                          widget.tactics[index],
                                        )) {
                                          setState(() {
                                            widget.selectedItems!.remove(
                                              widget.tactics[index],
                                            );
                                          });
                                        } else {
                                          setState(() {
                                            widget.selectedItems!
                                                .add(widget.tactics[index]);
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                );
                              },
                            ),
                    ],
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}
