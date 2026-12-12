import 'package:evently/core/extensions/extensions.dart';
import 'package:evently/core/services/firebase_firestore_serivce.dart';
import 'package:evently/core/services/snack_bar_service.dart';
import 'package:evently/main.dart';
import 'package:evently/models/event_data_model.dart';
import 'package:evently/modules/createEvent/select_location_view.dart';
import 'package:evently/modules/createEvent/widgets/tab_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/color_palette.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/event_category.dart';

class CreateNewEventView extends StatefulWidget {
  const CreateNewEventView({super.key});

  @override
  State<CreateNewEventView> createState() => _CreateNewEventViewState();
}

class _CreateNewEventViewState extends State<CreateNewEventView> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  int selectedTap = 0;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  double? selectedLatitude;
  double? selectedLongitude;

  List<EventCategory> eventCategories = [
    EventCategory(
      eventCategoryName: "Book Club",
      eventCategoryIcon: Icons.menu_book_outlined,
      eventCategoryImg: "assets/images/book_club_img.png",
    ),
    EventCategory(
        eventCategoryName: "Sport",
        eventCategoryIcon: Icons.directions_bike,
        eventCategoryImg: "assets/images/sport_img.png"),
    EventCategory(
        eventCategoryName: "BirthDay",
        eventCategoryIcon: Icons.cake_outlined,
        eventCategoryImg: "assets/images/birthday_img.png"),
    EventCategory(
        eventCategoryName: "Meeting",
        eventCategoryIcon: Icons.meeting_room_outlined,
        eventCategoryImg: "assets/images/meeting_img.png"),
    EventCategory(
        eventCategoryName: "Holiday",
        eventCategoryIcon: Icons.holiday_village_outlined,
        eventCategoryImg: "assets/images/holiday_img.png"),
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Create new event"),
      ),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 1.0.width,
                height: 0.26.height,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.0),
                  child: Image.asset(
                    eventCategories[selectedTap].eventCategoryImg,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              DefaultTabController(
                length: 5,
                child: TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    indicatorPadding: EdgeInsets.zero,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 6.0),
                    padding:
                        const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                    indicator: const BoxDecoration(),
                    onTap: (value) {
                      setState(() {
                        selectedTap = value;
                      });
                    },
                    tabs: eventCategories.map(
                      (element) {
                        return TabWidget(
                          eventCategory: element,
                          isSelected:
                              selectedTap == eventCategories.indexOf(element),
                        );
                      },
                    ).toList()),
              ),
              const SizedBox(height: 10),
              Text(
                "Title",
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _titleController,
                hint: "Event Title",
                hintColor: ColorPalette.generalGreyColor,
                onValidate: (value) => value == null || value.trim().isEmpty
                    ? "Please enter an event title"
                    : null,
                prefixIcon: const Icon(
                  Icons.edit_note_outlined,
                  color: ColorPalette.generalGreyColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Description",
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _descriptionController,
                hint: "Event Description",
                hintColor: ColorPalette.generalGreyColor,
                maxLines: 4,
                onValidate: (value) => value == null || value.trim().isEmpty
                    ? "Please enter an event description"
                    : null,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.calendar_month),
                  const SizedBox(width: 10),
                  Text(
                    "Event Date",
                    style: theme.textTheme.titleMedium,
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      selectEventDate(context);
                    },
                    child: Text(
                      selectedDate != null
                          ? DateFormat("dd MMM yyyy").format(selectedDate!)
                          : "Choose Date",
                      style: theme.textTheme.titleMedium?.copyWith(
                          color: ColorPalette.primaryColor,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.access_time),
                  const SizedBox(width: 10),
                  Text("Event Time", style: theme.textTheme.titleMedium),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => selectEventTime(context),
                    child: Text(
                      selectedTime == null
                          ? "Choose Time"
                          : selectedTime!.format(context),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: ColorPalette.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                "Location",
                style: theme.textTheme.titleMedium?.copyWith(),
              ),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _locationController,
                hint: "Enter event location (optional)",
                hintColor: ColorPalette.generalGreyColor,
                prefixIcon: const Icon(
                  Icons.location_on_outlined,
                  color: ColorPalette.generalGreyColor,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final LatLng? location = await Navigator.push<LatLng>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SelectLocationView(
                          initialLocation: selectedLatitude != null &&
                                  selectedLongitude != null
                              ? LatLng(selectedLatitude!, selectedLongitude!)
                              : null,
                        ),
                      ),
                    );
                    if (location != null) {
                      setState(() {
                        selectedLatitude = location.latitude;
                        selectedLongitude = location.longitude;
                      });
                    }
                  },
                  icon: const Icon(
                    Icons.map_outlined,
                    color: ColorPalette.primaryColor,
                  ),
                  label: Text(
                    selectedLatitude != null && selectedLongitude != null
                        ? "Location on Map: ${selectedLatitude!.toStringAsFixed(4)}, ${selectedLongitude!.toStringAsFixed(4)}"
                        : "Choose Location on Map",
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: ColorPalette.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(
                        color: ColorPalette.primaryColor, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      if (selectedDate != null) {
                        EventDataModel data = EventDataModel(
                          eventTitle: _titleController.text,
                          eventDescription: _descriptionController.text,
                          eventImage:
                              eventCategories[selectedTap].eventCategoryImg,
                          eventDate: DateTime(
                            selectedDate!.year,
                            selectedDate!.month,
                            selectedDate!.day,
                            selectedTime?.hour ?? 0,
                            selectedTime?.minute ?? 0,
                          ),
                          eventCategory:
                              eventCategories[selectedTap].eventCategoryName,
                          eventLocation: _locationController.text.trim(),
                          latitude: selectedLatitude,
                          longitude: selectedLongitude,
                        );

                        EasyLoading.show();
                        FirebaseFirestoreService.createNewEvent(data).then(
                          (value) {
                            EasyLoading.dismiss();
                            if (value == true) {
                              navigatorKey.currentState!.pop();
                              SnackBarService.showSuccessMessage(
                                  "Event was successfully created");
                            } else {
                              SnackBarService.showErrorMessage(
                                  "Could not create event. Please try again.");
                            }
                          },
                        );
                      } else {
                        SnackBarService.showErrorMessage(
                            "you must select event date");
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 12),
                      elevation: 0,
                      backgroundColor: ColorPalette.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      side: const BorderSide(color: ColorPalette.primaryColor)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Add Event",
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ColorPalette.white,
                        ),
                      ),
                    ],
                  )),
              const SizedBox(height: 20),
            ],
          ).setHorizontalPadding(context, 0.04),
        ),
      ),
    );
  }

  void selectEventDate(BuildContext context) async {
    DateTime? newDate = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 365),
      ),
    );

    if (newDate != null) {
      setState(() {
        selectedDate = newDate;
      });
      // print(selectedDate);
    }
  }

  void selectEventTime(BuildContext context) async {
    TimeOfDay? newTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (newTime != null) {
      setState(() {
        selectedTime = newTime;
      });
      // print(selectedTime);
    }
  }
}
