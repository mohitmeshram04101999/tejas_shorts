import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:socialhook/common/controller/base_controller.dart';
import 'package:socialhook/common/manager/logger.dart';
import '../model/discussion_group_model.dart';

class DiscussionComment {
  final String id;
  final String userName;
  final String userAvatar;
  final String text;
  int upVotes;
  int downVotes;
  final DateTime createdAt;
  final String? parentId;
  List<DiscussionComment> replies;

  DiscussionComment({
    required this.id,
    required this.userName,
    required this.userAvatar,
    required this.text,
    this.upVotes = 0,
    this.downVotes = 0,
    required this.createdAt,
    this.parentId,
    List<DiscussionComment>? replies,
  }) : replies = replies ?? [];

  int get score => upVotes - downVotes;
}

class DiscussionGroupController extends BaseController {
  final DiscussionGroup group;

  DiscussionGroupController(this.group);

  RxList<DiscussionComment> comments = <DiscussionComment>[].obs;

  TextEditingController mainCommentController = TextEditingController();
  TextEditingController replyController = TextEditingController();

  RxString activeReplyToId = ''.obs;
  RxList<String> expandedCommentIds = <String>[].obs;

  Timer? countdownTimer;
  Rx<Duration> remainingTime = const Duration().obs;

  @override
  void onInit() {
    super.onInit();
    _initializeDummyComments();
    _initializeCountdown();
  }

  @override
  void onClose() {
    countdownTimer?.cancel();
    mainCommentController.dispose();
    replyController.dispose();
    super.onClose();
  }

  void _initializeDummyComments() {
    final now = DateTime.now();

    final comment1 = DiscussionComment(
      id: 'c1',
      userName: 'Alex Johnson',
      userAvatar: '',
      text:
          'I love this topic! What do you think is the biggest challenge here?',
      upVotes: 18,
      downVotes: 2,
      createdAt: now.subtract(const Duration(minutes: 12)),
    );

    final comment2 = DiscussionComment(
      id: 'c2',
      userName: 'Sophia Lee',
      userAvatar: '',
      text:
          'Great insights everyone, I think the future is all about collaboration.',
      upVotes: 25,
      downVotes: 1,
      createdAt: now.subtract(const Duration(minutes: 20)),
    );

    final comment3 = DiscussionComment(
      id: 'c3',
      userName: 'Michael Chen',
      userAvatar: '',
      text: 'Can someone share a real-life example related to this?',
      upVotes: 7,
      downVotes: 0,
      createdAt: now.subtract(const Duration(minutes: 5)),
    );

    comment1.replies.addAll([
      DiscussionComment(
        id: 'c1_r1',
        parentId: 'c1',
        userName: 'You',
        userAvatar: '',
        text: 'For me, the biggest challenge is staying consistent every day.',
        upVotes: 6,
        downVotes: 0,
        createdAt: now.subtract(const Duration(minutes: 8)),
      ),
      DiscussionComment(
        id: 'c1_r2',
        parentId: 'c1',
        userName: 'Emma Wilson',
        userAvatar: '',
        text:
            'Agree! Consistency is everything when you want long-term results.',
        upVotes: 4,
        downVotes: 1,
        createdAt: now.subtract(const Duration(minutes: 6)),
      ),
    ]);

    comment2.replies.add(
      DiscussionComment(
        id: 'c2_r1',
        parentId: 'c2',
        userName: 'David Park',
        userAvatar: '',
        text:
            'Totally, building together is much more powerful than competing.',
        upVotes: 3,
        downVotes: 0,
        createdAt: now.subtract(const Duration(minutes: 15)),
      ),
    );

    comments.assignAll([comment2, comment1, comment3]);
    _resortComments();
  }

  void _initializeCountdown() {
    if (group.endTime == null) return;

    _updateRemainingTime();
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateRemainingTime();
    });
  }

  void _updateRemainingTime() {
    if (group.endTime == null) return;
    final now = DateTime.now();
    if (now.isAfter(group.endTime!)) {
      remainingTime.value = Duration.zero;
      countdownTimer?.cancel();
    } else {
      remainingTime.value = group.endTime!.difference(now);
    }
  }

  String get formattedCountdown {
    final d = remainingTime.value;
    if (d == Duration.zero) return 'Ended';
    if (d.inDays > 0) {
      return '${d.inDays}d ${d.inHours % 24}h ${d.inMinutes % 60}m';
    } else if (d.inHours > 0) {
      return '${d.inHours}h ${d.inMinutes % 60}m';
    } else if (d.inMinutes > 0) {
      return '${d.inMinutes}m ${d.inSeconds % 60}s';
    } else {
      return '${d.inSeconds}s';
    }
  }

  List<DiscussionComment> get sortedComments {
    final list = [...comments];
    list.sort((a, b) {
      final scoreCompare = b.score.compareTo(a.score);
      if (scoreCompare != 0) return scoreCompare;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  void _resortComments() {
    comments.assignAll(sortedComments);
  }

  void addMainComment() {
    final text = mainCommentController.text.trim();
    if (text.isEmpty) return;

    final newComment = DiscussionComment(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      userName: 'You',
      userAvatar: '',
      text: text,
      createdAt: DateTime.now(),
    );

    comments.insert(0, newComment);
    mainCommentController.clear();
    _resortComments();
  }

  void toggleReplyBox(String commentId) {
    if (activeReplyToId.value == commentId) {
      activeReplyToId.value = '';
    } else {
      activeReplyToId.value = commentId;
    }
    replyController.clear();
  }

  bool isReplyBoxOpen(String commentId) => activeReplyToId.value == commentId;

  void submitReply(String parentId) {
    final text = replyController.text.trim();
    if (text.isEmpty) return;

    final parent = _findCommentById(parentId);
    if (parent == null) return;

    final reply = DiscussionComment(
      id: 'r_${DateTime.now().millisecondsSinceEpoch}',
      parentId: parentId,
      userName: 'You',
      userAvatar: '',
      text: text,
      createdAt: DateTime.now(),
    );

    parent.replies.add(reply);
    comments.refresh();
    replyController.clear();
    activeReplyToId.value = '';
  }

  void upVoteComment(String id, {String? replyId}) {
    _vote(id, isUpVote: true, replyId: replyId);
  }

  void downVoteComment(String id, {String? replyId}) {
    _vote(id, isUpVote: false, replyId: replyId);
  }

  void _vote(String id, {required bool isUpVote, String? replyId}) {
    try {
      final parent = _findCommentById(id);
      if (parent == null) return;

      DiscussionComment target = parent;
      if (replyId != null) {
        target = parent.replies.firstWhere((e) => e.id == replyId);
      }

      if (isUpVote) {
        target.upVotes += 1;
      } else {
        target.downVotes += 1;
      }

      comments.refresh();
      _resortComments();
    } catch (e) {
      Loggers.error('Vote error: $e');
    }
  }

  void toggleReplies(String commentId) {
    if (expandedCommentIds.contains(commentId)) {
      expandedCommentIds.remove(commentId);
    } else {
      expandedCommentIds.add(commentId);
    }
  }

  bool isRepliesExpanded(String commentId) =>
      expandedCommentIds.contains(commentId);

  DiscussionComment? _findCommentById(String id) {
    try {
      for (final c in comments) {
        if (c.id == id) return c;
        for (final r in c.replies) {
          if (r.id == id) return c;
        }
      }
      return null;
    } catch (e) {
      Loggers.error('Find comment error: $e');
      return null;
    }
  }
}
