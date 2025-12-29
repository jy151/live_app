import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/search.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/app_service.dart';

class AppSearchController extends GetxController {
  final state = SearchState();
  final AppService _appService = Get.find();
  Logger _logger = Logger();

  @override
  void onInit() {
    state.history = _appService.getSearchHistory() ?? [];
    _logger.i('history: ${state.history}');

    getHotKeyword();
    update();
    super.onInit();
  }

  void getHotKeyword() async {
    var data = await SearchApi.getHotKeyword();
    state.hotKeyword = data;
    update();
  }

  void search(String? keyword) {
    if (keyword == null && state.keyword.isEmpty) {
      return;
    }
    state.keyword = keyword ?? state.keyword;
    _appService.setSearchHistory(state.keyword);
    state.history = _appService.getSearchHistory() ?? [];
    update();
    Get.back();
    Get.toNamed(AppRouters.search_result, arguments: state.keyword);
  }

  void clearHistory() {
    _appService.clearSearchHistory();
    state.history = [];
    update();
  }
}

class SearchState {
  String keyword = '';
  var history = [];
  var hotKeyword = [];
}
