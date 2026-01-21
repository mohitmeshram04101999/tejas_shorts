import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:socialhook/common/controller/base_controller.dart';
import 'package:socialhook/common/functions/media_picker_helper.dart';
import 'package:socialhook/common/manager/logger.dart';
import 'package:socialhook/screen/conversation_section/controllers/discussion_list_controller.dart';
import 'package:socialhook/utilities/theme_res.dart';

class CreateConversationController extends BaseController {
  late PageController pageController;
  RxInt currentPage = 0.obs;
  Rx<XFile?> coverImage = Rx<XFile?>(null);
  TextEditingController titleController = TextEditingController();
  TextEditingController shortDescriptionController = TextEditingController();
  Rx<DateTime?> endTime = Rx<DateTime?>(null);

  Timer? countdownTimer;
  Rx<Duration> remainingTime = const Duration().obs;
  RxBool isCountdownActive = false.obs;

  @override
  void onInit() {
    super.onInit();
    pageController = PageController(initialPage: 0);
    _initializeCountdownTimer();
  }

  @override
  void onClose() {
    pageController.dispose();
    countdownTimer?.cancel();
    titleController.dispose();
    shortDescriptionController.dispose();
    super.onClose();
  }

  reset() {
    pageController.jumpTo(0);
    coverImage.value = null;
    titleController.clear();
    shortDescriptionController.clear();
    remainingTime.value = const Duration();
  }

  // Page Navigation
  void goToNextPage() {
    if (currentPage.value == 0) {
      // Validate cover image before moving to next page
      if (coverImage.value == null) {
        showSnackBar('Please select a cover image');
        return;
      }
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Validate form before creating
      if (_validateForm()) {
        createConversationGroup();
      }
    }
  }

  void goToPreviousPage() {
    if (currentPage.value > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  // Cover Image Selection
  Future<void> selectCoverImage() async {
    try {
      XFile? image = await MediaPickerHelper.shared.pickImage(
        source: ImageSource.gallery,
      );
      if (image != null) {
        coverImage.value = image;
        Loggers.success('Cover image selected: ${image.path}');
      }
    } catch (e) {
      Loggers.error('Error selecting cover image: $e');
      showSnackBar('Failed to select image');
    }
  }

  Future<void> selectCoverImageFromCamera() async {
    try {
      XFile? image = await MediaPickerHelper.shared.pickImage(
        source: ImageSource.camera,
      );
      if (image != null) {
        coverImage.value = image;
        Loggers.success('Cover image selected from camera: ${image.path}');
      }
    } catch (e) {
      Loggers.error('Error selecting cover image from camera: $e');
      showSnackBar('Failed to capture image');
    }
  }

  void removeCoverImage() {
    coverImage.value = null;
  }

  // End Time Selection
  Future<void> selectEndTime() async {
    try {
      // First select date
      DateTime? pickedDate = await showDatePicker(
        context: Get.context!,
        initialDate: DateTime.now().add(const Duration(days: 1)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: textDarkGrey(context),
                onPrimary: whitePure(context),
                onSurface: textDarkGrey(context),
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedDate == null) return;

      // Then select time
      TimeOfDay? pickedTime = await showTimePicker(
        context: Get.context!,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: textDarkGrey(context),
                onPrimary: whitePure(context),
                onSurface: textDarkGrey(context),
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime == null) return;

      // Combine date and time
      DateTime selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );

      // Validate that selected time is in the future
      if (selectedDateTime.isBefore(DateTime.now())) {
        showSnackBar('Please select a future date and time');
        return;
      }

      endTime.value = selectedDateTime;
      _startCountdownTimer();
      Loggers.success('End time selected: $selectedDateTime');
    } catch (e) {
      Loggers.error('Error selecting end time: $e');
      showSnackBar('Failed to select end time');
    }
  }

  // Form Validation
  bool _validateForm() {
    if (titleController.text.trim().isEmpty) {
      showSnackBar('Please enter a title');
      return false;
    }

    if (shortDescriptionController.text.trim().isEmpty) {
      showSnackBar('Please enter a short description');
      return false;
    }

    if (endTime.value == null) {
      showSnackBar('Please select an end time');
      return false;
    }

    if (endTime.value!.isBefore(DateTime.now())) {
      showSnackBar('End time must be in the future');
      return false;
    }

    return true;
  }

  // Create Conversation Group (Dummy for now)
  Future<void> createConversationGroup() async {
    try {
      showLoader();

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 2));

      // Dummy creation - replace with actual API call later
      Loggers.info('Creating conversation group with:');
      Loggers.info('Cover Image: ${coverImage.value?.path}');
      Loggers.info('Title: ${titleController.text}');
      Loggers.info('Description: ${shortDescriptionController.text}');
      Loggers.info('End Time: ${endTime.value}');

      // Add to DiscussionListController
      if (Get.isRegistered<DiscussionListController>()) {
        final discussionController = Get.find<DiscussionListController>();
        discussionController.addUserCreatedGroup(
          title: titleController.text.trim(),
          description: shortDescriptionController.text.trim(),
          coverPath: coverImage.value?.path,
          endTime: endTime.value,
        );
      }

      stopLoader();

      // Navigate back after successful creation
      Future.delayed(const Duration(milliseconds: 500), () {
        reset();
        Get.back();
        showSnackBar('Conversation group created successfully!');
      });
    } catch (e) {
      stopLoader();
      Loggers.error('Error creating conversation group: $e');
      showSnackBar('Failed to create conversation group');
    }
  }

  // Countdown Timer Logic
  void _initializeCountdownTimer() {
    if (endTime.value != null) {
      _startCountdownTimer();
    }
  }

  void _startCountdownTimer() {
    countdownTimer?.cancel();

    if (endTime.value == null) {
      isCountdownActive.value = false;
      remainingTime.value = const Duration();
      return;
    }

    isCountdownActive.value = true;

    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      DateTime now = DateTime.now();
      DateTime end = endTime.value!;

      if (now.isAfter(end)) {
        remainingTime.value = const Duration();
        isCountdownActive.value = false;
        timer.cancel();
      } else {
        remainingTime.value = end.difference(now);
      }
    });
  }

  String getFormattedCountdown() {
    Duration duration = remainingTime.value;
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours % 24}h ${duration.inMinutes % 60}m';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m ${duration.inSeconds % 60}s';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ${duration.inSeconds % 60}s';
    } else {
      return '${duration.inSeconds}s';
    }
  }

  String getFormattedEndTime() {
    if (endTime.value == null) return 'Not selected';
    DateTime date = endTime.value!;
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
