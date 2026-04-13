import 'package:chattik/app_data/resources/resource.dart';
import 'package:chattik/screens/payments/points/model/points_plan_model.dart';
import '../../screens/onboarding/model/onboarding_model.dart';

class AppList {
  final List<Map<String, String>> generalQuestions = [
    {
      'question': 'What is Chattick?',
      'answer':
          'Chattick is a secure and fast messaging app that allows users to send text messages, voice messages, make voice/video calls, and share media files seamlessly.'
    },
    {
      "question": "Is Chattick free to use?",
      "answer":
          "Yes, Chattick is free to use. You can send messages, make voice/video calls, and share media files without any charges."
    },
    {
      "question": "On which platforms is Chattick available?",
      "answer":
          "Chattick is available on both Android and iOS platforms. You can download the app from Google Play Store and Apple App Store."
    },
    {
      "question": "How do I create an account on Chattick?",
      "answer":
          "To create an account on Chattick, download the app from Google Play Store or Apple App Store. Open the app and enter your phone number. You will receive an OTP on your phone number. Enter the OTP to verify your phone number. Once verified, you can set up your profile and start using the app."
    }
  ];

  final List<Map<String, String>> privacyQuestions = [
    {
      'question': 'Is Chattick secure?',
      'answer':
          'Yes, Chattick is secure. We use end-to-end encryption to protect your messages from unauthorized access. Only you and the recipient can read the messages.'
    },
    {
      "question": "How can I block or report a user?",
      "answer":
          "To block or report a user on Chattick, go to the chat screen with the user you want to block or report. Tap on the user's profile and select the 'Block User' or 'Report User' option. Follow the on-screen instructions to block or report the user."
    },
    {
      "question": "Does Chattick store my messages?",
      "answer":
          "Chattick does not store your messages on its servers. Your messages are stored on your device and the recipient's device. We do not have access to your messages."
    },
  ];

  final List<Map<String, String>> featuresQuestions = [
    {
      'question': 'Does Chattick support group chats?',
      'answer':
          'Yes, Chattick supports group chats. You can create a group chat with multiple users and chat, share media files, and make voice/video calls in the group.'
    },
    {
      "question": "Can I make voice/video calls on Chattick?",
      "answer":
          "Yes, you can make voice and video calls on Chattick. Simply open the chat screen with the user you want to call and tap on the phone or video icon at the top of the screen. The call will be connected once the recipient accepts it."
    },
    {
      "question": "How do I send disappearing messages?",
      "answer":
          "To send disappearing messages on Chattick, open the chat screen with the user you want to send the message to. Tap on the three dots at the top of the screen and select the 'Disappearing Messages' option. Set the timer for the message to disappear and send the message."
    },
  ];

  final List<String> tutorials = [
    'How to Create and Customize Your Chattick Profile',
    'How to Add and Manage Contacts on Chattick',
    'How do I create an account on Chattick',
  ];
  final List<String> msgCallsTutorial = [
    "How to Send Text Messages, Voice Messages, and Media on Chattick",
    "How to Make Voice and Video Calls on Chattick",
    "How to Use Group Chats and Manage Group Settings",
    "How to Send Disappearing Messages for Extra Privacy"
  ];

  final List<Map<String, dynamic>> ticketRequest = [
    {
      'ticketId': '#00124758',
      "isOpen": true,
    },
    {
      "ticketId": "#00124757",
      "isOpen": true,
    },
    {
      "ticketId": "#00124756",
      "isOpen": false,
    }
  ];

  final List<String> blockList = [
    "James Smith",
    "Linda Williams",
    "Patricia Brown",
    "Thomas Moore",
    "Mary Johnson",
    "Ashfaq Darzi",
    "Baji Baby",
    "Boota Cablewala",
    "Sarah Taylor"
  ];
  final List<String> customContactList = [
    "Family (55)",
    "Friends (80)",
    "Work (80)",
  ];

  final List<String> freemiumFeatures = [
    "Secure one-on-one messaging",
    "End-to-end encryption for chats",
    "No ads, no data selling",
    "Limited file sharing (up to 10MB per file)",
    "Basic themes & stickers",
  ];

  final List<String> standardFeatures = [
    "Everything in Freemium PLUS",
    "Group chats with advanced controls",
    "Customizable themes & exclusive stickers"
        "Voice & video calls (standard quality)",
    "Increased file-sharing limit (up to 100MB per file",
  ];

  final List<String> premiumFeatures = [
    "Unlimited file sharing (up to 1GB per file)",
    "HD voice & video calls",
    "Exclusive badges & premium themes",
    "Access to premium rewards & perks",
    "Priority customer support"
  ];

  final List<OnboardingModel> onboardingItems = [
    OnboardingModel(
      title: R.strings.onboardingTitle1,
      description: R.strings.onboardingDescription1,
      imageUrl: R.images.vector1,
    ),
    OnboardingModel(
      title: R.strings.onboardingTitle2,
      description: R.strings.onboardingDescription2,
      imageUrl: R.images.vector2,
    ),
    OnboardingModel(
      title: R.strings.onboardingTitle3,
      description: R.strings.onboardingDescription3,
      imageUrl: R.images.vector3,
    ),
    OnboardingModel(
      title: R.strings.onboardingTitle4,
      description: R.strings.onboardingDescription4,
      imageUrl: R.images.vector4,
    ),
    OnboardingModel(
      title: R.strings.onboardingTitle5,
      description: R.strings.onboardingDescription5,
      imageUrl: R.images.vector5,
    ),
    OnboardingModel(
      title: R.strings.onboardingTitle6,
      description: R.strings.onboardingDescription6,
      imageUrl: R.images.vector6,
    ),
  ];

  final List<String> attachmentIcons = [
    R.images.sendGifIcon,
    R.images.sendCameraIcon,
    R.images.sendDocumentIcon,
    R.images.sendGalleryIcon,
    R.images.sendTimerMessageIcon,
  ];

  final List<String> attachmentOptionText = [
    "Send Gift",
    "Camera",
    "Document",
    "Gallery",
    "Schedule Message"
  ];

  final List<String> plusButtonOptionText = [
    "Buy Points",
    "Invite Contact",
    "Create New Chat",
    "Add New Contact",
    "Create New Group"
  ];

  final List<String> plusButtonIcons = [
    R.images.plusBuyPointsIcon,
    R.images.plusInviteContactIcon,
    R.images.plusCreateNewChatIcon,
    R.images.plusAddNewContactIcon,
    R.images.plusCreateNewGroupIcon
  ];

  final List<String> conversationOptionText = [
    "Pin/Unpin",
    "Delete chat",
    "Clear chat",
    "Mark as read/unread",
    "Mute/Unmute chat",
    "Block this contact",
    "View contact",
    "Archive chat",
  ];

  final List<String> groupConversationOptionText = [
    "Pin/Unpin",
    "Delete chat",
    "Clear chat",
    "Mark as read/unread",
    "Leave group",
    "View group info",
    "Archive chat",
  ];

  final List<PointsPlanModel> pointsPlanList = [
    PointsPlanModel(
        planName: "Basic",
        price: 1,
        points: 20,
        priceLabel: "\$1.00",
        displayName: "20 Points"),
    PointsPlanModel(
        planName: "Standard",
        price: 5,
        points: 100,
        priceLabel: "\$5.00",
        displayName: "100 Points"),
    PointsPlanModel(
        planName: "Premium",
        price: 10,
        points: 200,
        priceLabel: "\$10.00",
        displayName: "200 Points"),
  ];
}
