import 'package:get/get.dart';
import 'package:socialhook/common/controller/base_controller.dart';
import 'package:socialhook/common/manager/logger.dart';
import 'package:socialhook/screen/conversation_section/discussion_group_screen.dart';
import 'package:socialhook/screen/conversation_section/model/discussion_group_model.dart';

class DiscussionListController extends BaseController {
  // List of all discussion groups
  RxList<DiscussionGroup> discussionGroups = <DiscussionGroup>[].obs;

  @override
  void onInit() {
    super.onInit();
    _initializeDemoGroups();
  }

  // Initialize with demo groups
  void _initializeDemoGroups() {
    discussionGroups.addAll([
      DiscussionGroup(
        id: 'demo_1',
        title: 'Tech Innovation',
        description:
            'Discuss the latest trends in technology and innovation. Share your ideas and thoughts.',
        coverPath: null,
        endTime: DateTime.now().add(const Duration(days: 5)),
        isCreatedByMe: false,
      ),
      DiscussionGroup(
        id: 'demo_2',
        title: 'Art & Design',
        description:
            'A space for artists and designers to share their work and get feedback.',
        coverPath: null,
        endTime: DateTime.now().add(const Duration(days: 10)),
        isCreatedByMe: false,
      ),
      DiscussionGroup(
        id: 'demo_3',
        title: 'Business Strategies',
        description:
            'Learn and discuss effective business strategies with entrepreneurs.',
        coverPath: null,
        endTime: DateTime.now().add(const Duration(days: 7)),
        isCreatedByMe: false,
      ),
      DiscussionGroup(
        id: 'demo_4',
        title: 'Health & Wellness',
        description:
            'Share tips and experiences about maintaining a healthy lifestyle.',
        coverPath: null,
        endTime: DateTime.now().add(const Duration(days: 15)),
        isCreatedByMe: false,
      ),
    ]);
    Loggers.info('Demo groups initialized: ${discussionGroups.length}');
  }

  // Add a new group created by user
  void addUserCreatedGroup({
    required String title,
    required String description,
    String? coverPath,
    DateTime? endTime,
  }) {
    final newGroup = DiscussionGroup(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      coverPath: coverPath,
      endTime: endTime,
      isCreatedByMe: true,
    );

    // Add at the beginning of the list
    discussionGroups.insert(0, newGroup);
    Loggers.success('New group added: ${newGroup.title}');
  }

  // Get groups created by current user
  List<DiscussionGroup> get myGroups {
    return discussionGroups.where((group) => group.isCreatedByMe).toList();
  }

  // Get demo/other groups
  List<DiscussionGroup> get otherGroups {
    return discussionGroups.where((group) => !group.isCreatedByMe).toList();
  }

  // Start conversation for a group
  void startConversation(DiscussionGroup group) {
    Loggers.info('Starting conversation for group: ${group.title}');
    Get.to(() => DiscussionGroupScreen(group: group));
  }
}
