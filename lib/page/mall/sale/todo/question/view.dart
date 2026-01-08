import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/src/widgets/framework.dart';

class QuestionView extends GetView<QuestionController> {
  const QuestionView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<QuestionController>(
      builder: (controller) {
        if (controller.state.question.isEmpty) {
          return Center(child: CupertinoActivityIndicator());
        }
        var index = controller.state.questionIndex;
        var item = controller.state.question[index];
        var content = item['content'];
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: _buildAppBar(),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: DefaultTextStyle(
                    style: TextStyle(fontSize: 16, color: Colors.black),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("${item['title']}"),
                          SizedBox(height: 12),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: content.length,
                            itemBuilder: (context, index) {
                              var question = content[index];
                              return GestureDetector(
                                onTap: () => controller.selectAnswer(index),
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: 12,
                                    bottom: 12,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    // mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color:
                                              controller.state.answerIndex ==
                                                  index
                                              ? Color(0xFFF37D1E)
                                              : Color(0xFFF5F5F5),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Color.fromRGBO(
                                                166,
                                                166,
                                                166,
                                                0.25,
                                              ),
                                              blurRadius: 7,
                                              offset: Offset(0, 0),
                                            ),
                                          ],
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(28),
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            "${question['option']}",
                                            style: TextStyle(
                                              color:
                                                  controller
                                                          .state
                                                          .answerIndex ==
                                                      index
                                                  ? Colors.white
                                                  : Colors.black,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text('${question['value']}'),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Spacer(),
              SizedBox(
                width: 231,
                height: 34,
                child: ElevatedButton(
                  onPressed: () {
                    controller.nextQuestion();
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(
                      // Linear gradient for ElevatedButton.
                      // We use a workaround by using decoration for the button's child.
                      Colors.transparent,
                    ),
                    elevation: WidgetStateProperty.all(0),
                    shape: WidgetStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    padding: WidgetStateProperty.all(EdgeInsets.zero),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFEE8441), Color(0xFFE8563D)],
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: Builder(
                        builder: (context) {
                          var index = controller.state.questionIndex;
                          var item = controller.state.question[index];
                          if (index == controller.state.question.length - 1) {
                            return Text('完成');
                          }
                          return Text(
                            '下一题',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Spacer(),
              Divider(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Builder(
                        builder: (context) {
                          var index = controller.state.questionIndex;
                          var item = controller.state.question[index];
                          if (controller.state.showAnswer) {
                            return Text('正确答案：${item['answer']}');
                          }
                          return Text('');
                        },
                      ),
                      Spacer(),
                      Text(
                        "${controller.state.questionIndex} / ${controller.state.question.length}",
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('答题', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
