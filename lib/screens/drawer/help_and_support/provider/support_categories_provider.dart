// fetch and save the state of support categories.
import 'package:chattik/screens/drawer/help_and_support/model/support_category_model.dart';
import 'package:chattik/screens/drawer/help_and_support/service/support_request_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final supportCategoriesProvider = FutureProvider<List<SupportCategoryModel>>(
  (ref) async {
    final res = await SupportRequestService().fetchSupportCategories();
    return res ?? [];
  },
);
