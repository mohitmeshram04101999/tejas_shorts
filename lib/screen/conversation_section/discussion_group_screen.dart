import 'dart:io';

import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:socialhook/common/widget/custom_app_bar.dart';
import 'package:socialhook/common/widget/text_button_custom.dart';
import 'package:socialhook/utilities/text_style_custom.dart';
import 'package:socialhook/utilities/theme_res.dart';

import 'controllers/discussion_group_controller.dart';
import 'model/discussion_group_model.dart';

class DiscussionGroupScreen extends StatelessWidget {
  final DiscussionGroup group;

  const DiscussionGroupScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DiscussionGroupController(group));

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor(context),
      body: Column(
        children: [
          CustomAppBar(title: group.title, subTitle: 'Discussion'),
          Expanded(
            child: Obx(
              () => ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  _buildHeader(context, controller),
                  const SizedBox(height: 16),
                  ...controller.sortedComments
                      .map((c) => _buildCommentCard(context, controller, c))
                      .toList(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          _buildMainInputBar(context, controller),
        ],
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, DiscussionGroupController controller) {
    return Container(
      decoration: ShapeDecoration(
        color: bgLightGrey(context),
        shape: SmoothRectangleBorder(
          borderRadius:
              SmoothBorderRadius(cornerRadius: 18, cornerSmoothing: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover image with gradient + points + timer
          ClipSmoothRect(
            radius: SmoothBorderRadius(
              cornerRadius: 18,
              cornerSmoothing: 1,
            ),
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: 210,
                  color: bgMediumGrey(context),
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
                                themeAccentSolid(context)
                                    .withValues(alpha: 0.5),
                                blueFollow(context).withValues(alpha: 0.4),
                              ],
                            ),
                          ),
                        ),
                ),
                Container(
                  width: double.infinity,
                  height: 210,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        blackPure(context).withValues(alpha: 0.15),
                        Colors.transparent,
                        blackPure(context).withValues(alpha: 0.4),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: ShapeDecoration(
                      color: blackPure(context).withValues(alpha: 0.55),
                      shape: SmoothRectangleBorder(
                        borderRadius: SmoothBorderRadius(
                            cornerRadius: 20, cornerSmoothing: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.bolt, size: 16, color: Colors.amber),
                        const SizedBox(width: 6),
                        Text(
                          '${_totalPoints(controller)} points',
                          style: TextStyleCustom.outFitRegular400(
                            color: whitePure(context),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (group.endTime != null)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Obx(
                      () => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: ShapeDecoration(
                          color: blackPure(context).withValues(alpha: 0.55),
                          shape: SmoothRectangleBorder(
                            borderRadius: SmoothBorderRadius(
                                cornerRadius: 20, cornerSmoothing: 1),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.timer_outlined,
                                size: 16, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              controller.formattedCountdown,
                              style: TextStyleCustom.outFitRegular400(
                                color: whitePure(context),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Text(
                    group.title,
                    style: TextStyleCustom.unboundedMedium500(
                      color: whitePure(context),
                      fontSize: 20,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              group.description,
              style: TextStyleCustom.outFitLight300(
                color: textDarkGrey(context),
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  int _totalPoints(DiscussionGroupController controller) {
    int total = 0;
    for (final c in controller.comments) {
      total += c.score;
      for (final r in c.replies) {
        total += r.score;
      }
    }
    return total;
  }

  Widget _buildCommentCard(BuildContext context,
      DiscussionGroupController controller, DiscussionComment comment) {
    final score = comment.score;
    final hasReplies = comment.replies.isNotEmpty;
    final isExpanded = controller.isRepliesExpanded(comment.id);
    final isReplyBoxOpen = controller.isReplyBoxOpen(comment.id);

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: ShapeDecoration(
        color: bgLightGrey(context),
        shape: SmoothRectangleBorder(
          borderRadius:
              SmoothBorderRadius(cornerRadius: 14, cornerSmoothing: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: textDarkGrey(context).withValues(alpha: 0.2),
                child: Text(
                  (comment.userName.isNotEmpty ? comment.userName[0] : 'U')
                      .toUpperCase(),
                  style: TextStyleCustom.outFitMedium500(
                    color: textDarkGrey(context),
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          comment.userName,
                          style: TextStyleCustom.outFitMedium500(
                            color: textDarkGrey(context),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _timeAgo(comment.createdAt),
                          style: TextStyleCustom.outFitLight300(
                            color: textLightGrey(context),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      comment.text,
                      style: TextStyleCustom.outFitRegular400(
                        color: textDarkGrey(context),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              InkWell(
                onTap: () => controller.upVoteComment(comment.id),
                child: Row(
                  children: [
                    Icon(Icons.arrow_upward,
                        size: 20, color: textDarkGrey(context)),
                    const SizedBox(width: 4),
                    Text(
                      '$score',
                      style: TextStyleCustom.outFitRegular400(
                        color: textDarkGrey(context),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_downward,
                        size: 20, color: textDarkGrey(context)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              TextButton(
                onPressed: () => controller.toggleReplyBox(comment.id),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: Text(
                  'Reply',
                  style: TextStyleCustom.outFitRegular400(
                    color: textDarkGrey(context),
                    fontSize: 13,
                  ),
                ),
              ),
              if (hasReplies) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => controller.toggleReplies(comment.id),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: Text(
                    isExpanded
                        ? 'Hide replies (${comment.replies.length})'
                        : 'View replies (${comment.replies.length})',
                    style: TextStyleCustom.outFitRegular400(
                      color: textLightGrey(context),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (isReplyBoxOpen) ...[
            const SizedBox(height: 8),
            _buildReplyInput(context, controller, comment.id),
          ],
          if (hasReplies && isExpanded) ...[
            const SizedBox(height: 8),
            Column(
              children: comment.replies
                  .map(
                    (r) => _buildReplyCard(context, controller, comment, r),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReplyCard(
      BuildContext context,
      DiscussionGroupController controller,
      DiscussionComment parent,
      DiscussionComment reply) {
    final score = reply.score;
    final isReplyBoxOpen = controller.isReplyBoxOpen(reply.id);

    return Container(
      margin: const EdgeInsets.only(top: 6, left: 34),
      padding: const EdgeInsets.all(10),
      decoration: ShapeDecoration(
        color: scaffoldBackgroundColor(context),
        shape: SmoothRectangleBorder(
          borderRadius:
              SmoothBorderRadius(cornerRadius: 12, cornerSmoothing: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: textDarkGrey(context).withValues(alpha: 0.18),
                child: Text(
                  (reply.userName.isNotEmpty ? reply.userName[0] : 'U')
                      .toUpperCase(),
                  style: TextStyleCustom.outFitMedium500(
                    color: textDarkGrey(context),
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          reply.userName,
                          style: TextStyleCustom.outFitMedium500(
                            color: textDarkGrey(context),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _timeAgo(reply.createdAt),
                          style: TextStyleCustom.outFitLight300(
                            color: textLightGrey(context),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      reply.text,
                      style: TextStyleCustom.outFitRegular400(
                        color: textDarkGrey(context),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              InkWell(
                onTap: () =>
                    controller.upVoteComment(parent.id, replyId: reply.id),
                child: Row(
                  children: [
                    Icon(Icons.arrow_upward,
                        size: 18, color: textDarkGrey(context)),
                    const SizedBox(width: 2),
                    Text(
                      '$score',
                      style: TextStyleCustom.outFitRegular400(
                        color: textDarkGrey(context),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(Icons.arrow_downward,
                        size: 18, color: textDarkGrey(context)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: () => controller.toggleReplyBox(reply.id),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: Text(
                  'Reply',
                  style: TextStyleCustom.outFitRegular400(
                    color: textDarkGrey(context),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          if (isReplyBoxOpen) ...[
            const SizedBox(height: 6),
            _buildReplyInput(context, controller, reply.id),
          ],
        ],
      ),
    );
  }

  Widget _buildReplyInput(BuildContext context,
      DiscussionGroupController controller, String parentId) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: scaffoldBackgroundColor(context),
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: TextField(
              controller: controller.replyController,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Write a reply...',
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: () => controller.submitReply(parentId),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: textDarkGrey(context),
            child: Icon(Icons.send, size: 16, color: whitePure(context)),
          ),
        ),
      ],
    );
  }

  Widget _buildMainInputBar(
      BuildContext context, DiscussionGroupController controller) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: scaffoldBackgroundColor(context),
          boxShadow: [
            BoxShadow(
              color: blackPure(context).withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: bgLightGrey(context),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: controller.mainCommentController,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Add a comment...',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            TextButtonCustom(
              onTap: controller.addMainComment,
              title: 'Send',
              backgroundColor: textDarkGrey(context),
              titleColor: whitePure(context),
              margin: EdgeInsets.zero,
              btnHeight: 44,
              btnWidth: 80,
            ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
