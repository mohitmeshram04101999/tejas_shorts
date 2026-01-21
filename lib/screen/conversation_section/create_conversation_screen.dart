import 'dart:io';

import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:socialhook/common/widget/custom_app_bar.dart';
import 'package:socialhook/common/widget/custom_page_indicator.dart';
import 'package:socialhook/common/widget/text_button_custom.dart';
import 'package:socialhook/common/widget/text_field_custom.dart';
import 'package:socialhook/screen/conversation_section/controllers/create_converstion_contrller.dart';
import 'package:socialhook/utilities/asset_res.dart';
import 'package:socialhook/utilities/text_style_custom.dart';
import 'package:socialhook/utilities/theme_res.dart';

class CreateConversationScreen extends StatelessWidget {
  const CreateConversationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CreateConversationController());

    return Scaffold(
      body: Column(
        children: [
          CustomAppBar(title: 'Create Conversation Group'),
          _buildCountdownTimer(controller, context),
          Expanded(
            child: PageView(
              controller: controller.pageController,
              onPageChanged: controller.onPageChanged,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildCoverImagePage(controller, context),
                _buildFormPage(controller, context),
              ],
            ),
          ),
          CustomPageIndicator(
            length: 2,
            selectedIndex: controller.currentPage,
          ),
          _buildNavigationButtons(controller, context),
        ],
      ),
    );
  }

  Widget _buildCountdownTimer(
      CreateConversationController controller, BuildContext context) {
    return Obx(() {
      final isActive = controller.isCountdownActive.value;
      final remainingTime = controller.remainingTime.value;

      if (!isActive) {
        return const SizedBox.shrink();
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: bgLightGrey(context),
          border: Border(
            bottom: BorderSide(
              color: textLightGrey(context).withValues(alpha: 0.2),
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.timer_outlined,
              color: textDarkGrey(context),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              _formatCountdown(remainingTime),
              style: TextStyleCustom.outFitSemiBold600(
                color: textDarkGrey(context),
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    });
  }

  String _formatCountdown(Duration duration) {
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

  Widget _buildCoverImagePage(
      CreateConversationController controller, BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    'Cover Image',
                    style: TextStyleCustom.outFitBold700(
                      color: textDarkGrey(context),
                      fontSize: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select a cover image for your conversation group',
                    style: TextStyleCustom.outFitLight300(
                      color: textLightGrey(context),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildCoverImagePicker(controller, context),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCoverImagePicker(
      CreateConversationController controller, BuildContext context) {
    return Obx(() {
      final coverImage = controller.coverImage.value;

      if (coverImage != null) {
        return Stack(
          children: [
            ClipSmoothRect(
              radius: SmoothBorderRadius(cornerRadius: 20, cornerSmoothing: 1),
              child: Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxHeight: Get.height * 0.35,
                  minHeight: 200,
                ),
                decoration: BoxDecoration(
                  color: bgLightGrey(context),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Image.file(
                  File(coverImage.path),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 15,
              right: 15,
              child: InkWell(
                onTap: controller.removeCoverImage,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: ShapeDecoration(
                    color: blackPure(context).withValues(alpha: 0.6),
                    shape: const CircleBorder(),
                  ),
                  child: Image.asset(
                    AssetRes.icClose,
                    height: 18,
                    width: 18,
                    color: whitePure(context),
                  ),
                ),
              ),
            ),
          ],
        );
      }

      return InkWell(
        onTap: () => _showImageSourceSheet(controller, context),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: Get.height * 0.35,
            minHeight: 200,
          ),
          decoration: ShapeDecoration(
            color: bgLightGrey(context),
            shape: SmoothRectangleBorder(
              borderRadius: SmoothBorderRadius(
                cornerRadius: 20,
                cornerSmoothing: 1,
              ),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: ShapeDecoration(
                  color: textDarkGrey(context).withValues(alpha: 0.1),
                  shape: const CircleBorder(),
                ),
                child: Image.asset(
                  AssetRes.icImage,
                  height: 50,
                  width: 50,
                  color: textDarkGrey(context),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Tap to select cover image',
                style: TextStyleCustom.outFitMedium500(
                  color: textDarkGrey(context),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Gallery or Camera',
                style: TextStyleCustom.outFitLight300(
                  color: textLightGrey(context),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _showImageSourceSheet(
      CreateConversationController controller, BuildContext context) {
    Get.bottomSheet(
      Container(
        decoration: ShapeDecoration(
          color: scaffoldBackgroundColor(context),
          shape: SmoothRectangleBorder(
            borderRadius: SmoothBorderRadius.vertical(
              top: SmoothRadius(cornerRadius: 30, cornerSmoothing: 1),
            ),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: textLightGrey(context).withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: () {
                  Get.back();
                  controller.selectCoverImage();
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        AssetRes.icImage,
                        height: 24,
                        width: 24,
                        color: textDarkGrey(context),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Choose from Gallery',
                        style: TextStyleCustom.outFitRegular400(
                          color: textDarkGrey(context),
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(
                color: textLightGrey(context).withValues(alpha: 0.2),
                height: 1,
              ),
              InkWell(
                onTap: () {
                  Get.back();
                  controller.selectCoverImageFromCamera();
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        AssetRes.icCamera,
                        height: 24,
                        width: 24,
                        color: textDarkGrey(context),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Take Photo',
                        style: TextStyleCustom.outFitRegular400(
                          color: textDarkGrey(context),
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildFormPage(
      CreateConversationController controller, BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    'Group Details',
                    style: TextStyleCustom.outFitBold700(
                      color: textDarkGrey(context),
                      fontSize: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fill in the details for your conversation group',
                    style: TextStyleCustom.outFitLight300(
                      color: textLightGrey(context),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 30),
                  TextFieldCustom(
                    title: 'Title',
                    controller: controller.titleController,
                    hintText: 'Enter group title',
                  ),
                  const SizedBox(height: 20),
                  TextFieldCustom(
                    title: 'Short Description',
                    controller: controller.shortDescriptionController,
                    hintText: 'Enter short description',
                    height: 100,
                  ),
                  const SizedBox(height: 20),
                  _buildEndTimeSelector(controller, context),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEndTimeSelector(
      CreateConversationController controller, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            'End Time',
            style: TextStyleCustom.outFitRegular400(
              color: textDarkGrey(context),
              fontSize: 17,
            ),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: controller.selectEndTime,
          child: Container(
            height: 57,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: bgLightGrey(context),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  color: textDarkGrey(context),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() {
                    final endTime = controller.endTime.value;
                    final formattedTime = endTime == null
                        ? 'Not selected'
                        : '${endTime.day}/${endTime.month}/${endTime.year} ${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
                    return Text(
                      formattedTime,
                      style: TextStyleCustom.outFitLight300(
                        color: endTime == null
                            ? textLightGrey(context)
                            : textDarkGrey(context),
                        fontSize: 17,
                      ),
                    );
                  }),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: textLightGrey(context),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationButtons(
      CreateConversationController controller, BuildContext context) {
    return Obx(() {
      final currentPage = controller.currentPage.value;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Row(
          children: [
            if (currentPage > 0)
              Expanded(
                child: TextButtonCustom(
                  onTap: controller.goToPreviousPage,
                  title: 'Previous',
                  backgroundColor: bgLightGrey(context),
                  titleColor: textDarkGrey(context),
                  margin: EdgeInsets.zero,
                ),
              ),
            if (currentPage > 0) const SizedBox(width: 12),
            Expanded(
              child: TextButtonCustom(
                onTap: controller.goToNextPage,
                title: currentPage == 0 ? 'Next' : 'Create',
                backgroundColor: textDarkGrey(context),
                titleColor: whitePure(context),
                margin: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      );
    });
  }
}
