import 'dart:io';

import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:socialhook/common/widget/custom_app_bar.dart';
import 'package:socialhook/common/widget/text_button_custom.dart';
import 'package:socialhook/screen/conversation_section/controllers/discussion_list_controller.dart';
import 'package:socialhook/screen/conversation_section/model/discussion_group_model.dart';
import 'package:socialhook/utilities/text_style_custom.dart';
import 'package:socialhook/utilities/theme_res.dart';

class DiscussionScreen extends StatelessWidget {
  const DiscussionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DiscussionListController());

    return Scaffold(
      body: Column(
        children: [
          CustomAppBar(title: 'Groups'),
          Expanded(
            child: Obx(() {
              if (controller.discussionGroups.isEmpty) {
                return Center(
                  child: Text(
                    'No groups available',
                    style: TextStyleCustom.outFitRegular400(
                      color: textLightGrey(context),
                      fontSize: 16,
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: controller.discussionGroups.length,
                itemBuilder: (context, index) {
                  final group = controller.discussionGroups[index];
                  return _buildGroupCard(group, controller, context);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupCard(DiscussionGroup group,
      DiscussionListController controller, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: ShapeDecoration(
        color: scaffoldBackgroundColor(context),
        shape: SmoothRectangleBorder(
          borderRadius: SmoothBorderRadius(
            cornerRadius: 15,
            cornerSmoothing: 1,
          ),
        ),
        shadows: [
          BoxShadow(
            color: blackPure(context).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover Image
          ClipSmoothRect(
            radius: SmoothBorderRadius(
              cornerRadius: 15,
              cornerSmoothing: 1,
            ),
            child: Container(
              width: double.infinity,
              height: 180,
              color: bgLightGrey(context),
              child: group.coverPath != null
                  ? Image.file(
                      File(group.coverPath!),
                      fit: BoxFit.cover,
                    )
                  : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            textDarkGrey(context).withValues(alpha: 0.3),
                            textDarkGrey(context).withValues(alpha: 0.1),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.group,
                          size: 60,
                          color: textDarkGrey(context).withValues(alpha: 0.5),
                        ),
                      ),
                    ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  group.title,
                  style: TextStyleCustom.outFitBold700(
                    color: textDarkGrey(context),
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 8),
                // Description
                Text(
                  group.description,
                  style: TextStyleCustom.outFitLight300(
                    color: textLightGrey(context),
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                // End Time & Created By Badge
                Row(
                  children: [
                    if (group.endTime != null)
                      Row(
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 16,
                            color: textLightGrey(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatEndTime(group.endTime!),
                            style: TextStyleCustom.outFitLight300(
                              color: textLightGrey(context),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    const Spacer(),
                    if (group.isCreatedByMe)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: ShapeDecoration(
                          color: textDarkGrey(context).withValues(alpha: 0.1),
                          shape: SmoothRectangleBorder(
                            borderRadius: SmoothBorderRadius(
                              cornerRadius: 8,
                              cornerSmoothing: 1,
                            ),
                          ),
                        ),
                        child: Text(
                          'Created by you',
                          style: TextStyleCustom.outFitRegular400(
                            color: textDarkGrey(context),
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
                // Start Conversation Button (only for groups not created by user)
                if (!group.isCreatedByMe) ...[
                  const SizedBox(height: 15),
                  TextButtonCustom(
                    onTap: () => controller.startConversation(group),
                    title: 'Start Conversation',
                    backgroundColor: textDarkGrey(context),
                    titleColor: whitePure(context),
                    margin: EdgeInsets.zero,
                    btnHeight: 45,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatEndTime(DateTime endTime) {
    final now = DateTime.now();
    final difference = endTime.difference(now);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ${difference.inHours % 24}h left';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ${difference.inMinutes % 60}m left';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m left';
    } else {
      return 'Ended';
    }
  }
}
