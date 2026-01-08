import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/community.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class QuestionController extends GetxController {
  QuestionState state = QuestionState();
  @override
  void onInit() async {
    await getRandomQuestions();
    super.onInit();
  }

  Future<void> getRandomQuestions() async {
    var res = await CommunityApi.getRandomQuestions();
    state.question = res['info'];
    update();
  }

  /// 下一题
  void nextQuestion() async {
    // 获取当前题目
    var item = state.question[state.questionIndex];
    var content = item['content'];
    //当前答案
    var answer = item['answer'];
    //当前选择的答案
    var selectedAnswer = content[state.answerIndex]['option'];

    if (selectedAnswer != answer && !state.showAnswer) {
      state.showAnswer = true;
      state.hasError = true;
      update();
      return;
    }

    if (state.questionIndex == state.question.length - 1) {
      /// 答题完成提交
      try {
        EasyLoading.show(status: '提交中...');
        await CommunityApi.submitAnswer();
        EasyLoading.showSuccess('答题完成');
        Get.back();
        return;
      } catch (e) {
        showError(e, "提交失败，请联系管理员");
      }
    }
    state.questionIndex++;
    state.answerIndex = -1;
    state.showAnswer = false;
    update();
  }

  /// 选择答案
  void selectAnswer(int index) {
    state.answerIndex = index;
    update();
  }
}

class QuestionState {
  var question = [];

  /// 当前题目索引
  var questionIndex = 0;

  /// 当前选择的答案
  var answerIndex = -1;

  var showAnswer = false;

  var hasError = false;
}
