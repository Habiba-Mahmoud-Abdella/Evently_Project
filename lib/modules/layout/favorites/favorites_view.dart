import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently/core/extensions/extensions.dart';
import 'package:flutter/material.dart';

import '../../../core/services/firebase_firestore_serivce.dart';
import '../../../core/theme/color_palette.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../models/event_data_model.dart';
import '../home/widgets/event_card_widget.dart';

class FavoritesView extends StatefulWidget {
  const FavoritesView({super.key});

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var mediaQuery = MediaQuery.of(context);
    var theme = Theme.of(context);

    return SafeArea(
      child: Column(
        children: [
          CustomTextField(
            controller: _searchController,
            hint: "Search For Event",
            hintColor: ColorPalette.generalGreyColor,
            onChanged: (value) => setState(() => _searchQuery = value ?? ''),
            prefixIcon: const Icon(
              Icons.search,
              color: ColorPalette.generalGreyColor,
            ),
          ).setHorizontalPadding(context, 0.02),
          SizedBox(
            height: mediaQuery.size.height * 0.02,
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<EventDataModel>>(
              stream: FirebaseFirestoreService.getStreamFavoriteData(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Something went wrong",
                      ),
                      const SizedBox(),
                      IconButton(
                        onPressed: () {
                          setState(() {});
                        },
                        icon: const Icon(
                          Icons.refresh_outlined,
                          color: ColorPalette.primaryColor,
                        ),
                      )
                    ],
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: ColorPalette.primaryColor,
                    ),
                  );
                }

                List<EventDataModel> eventDataList = snapshot.data!.docs.map(
                  (element) {
                    return element.data();
                  },
                ).toList();

                eventDataList = eventDataList.where((event) {
                  final query = _searchQuery.trim().toLowerCase();
                  return event.eventTitle.toLowerCase().contains(query) ||
                      event.eventCategory.toLowerCase().contains(query);
                }).toList();

                return eventDataList.isNotEmpty
                    ? ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        itemBuilder: (context, index) => EventCardWidget(
                          eventDataModel: eventDataList[index],
                        ),
                        separatorBuilder: (context, index) => const SizedBox(
                          height: 10,
                        ),
                        itemCount: eventDataList.length,
                      )
                    : Center(
                        child: Text(
                          _searchQuery.isEmpty
                              ? "No Favorite Events Yet..!"
                              : "No matching favorite events found.",
                          style: theme.textTheme.titleLarge,
                        ),
                      );
              },
            ),
          ),
          // Expanded(
          //   child: ListView.separated(
          //     padding: const EdgeInsets.symmetric(horizontal: 10),
          //     itemBuilder: (context, index) => EventCardWidget(
          //       eventDataModel: ,
          //     ),
          //     separatorBuilder: (context, index) => const SizedBox(
          //       height: 10,
          //     ),
          //     itemCount: 4,
          //   ),
          // ),
          SizedBox(
            height: mediaQuery.size.height * 0.02,
          ),
        ],
      ),
    );
  }
}
