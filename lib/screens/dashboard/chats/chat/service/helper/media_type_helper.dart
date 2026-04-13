import '../../model/message_model.dart';

class MediaTypeHelper {
  static MessageType getMessageTypeFromExtension(String filePath) {
    final extension = filePath.toLowerCase().split('.').last;

    if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(extension)) {
      return MessageType.image;
    } else if (['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(extension)) {
      return MessageType.video;
    } else if (['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt']
        .contains(extension)) {
      return MessageType.document;
    } else if (['mp3', 'm4a', 'aac', 'wav', 'ogg'].contains(extension)) {
      return MessageType.audio;
    } else {
      return MessageType.document; // default fallback
    }
  }

  static String getConversationText(MessageType type, int count) {
    switch (type) {
      case MessageType.image:
        return count > 1 ? "Sent $count photos" : "Sent a photo";
      case MessageType.video:
        return count > 1 ? "Sent $count videos" : "Sent a video";
      case MessageType.document:
        return count > 1 ? "Sent $count documents" : "Sent a document";
      case MessageType.audio:
        return count > 1 ? "Sent $count voice notes" : "Sent a voice note";
      case MessageType.gift:
        return count > 1 ? "Sent $count gifts" : "Sent a gift";
      default:
        return count > 1 ? "Sent $count files" : "Sent a file";
    }
  }
}
