import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:cached_network_image/cached_network_image.dart';


class TodoShareView extends GetView<TodoShareController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<TodoShareController>(
      builder: (controller) {
        if (controller.state.pic.isEmpty) {
          return SizedBox.shrink();
        }
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: _buildAppBar(),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (controller.state.pic.isEmpty) {
                        return SizedBox.shrink();
                      }
                      return Swiper(
                        itemCount: controller.state.pic.length,
                        itemBuilder: (context, index) {
                          return CachedNetworkImage(
                            errorWidget: (context, url, error) => Errorimage(),
                            imageUrl: controller.state.pic[index],
                            fit: BoxFit.fitWidth,
                          );
                        },
                        onIndexChanged: (index) {
                          controller.state.index = index;
                        },
                      );
                    }
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  child: SafeArea(
                    child: Center(
                      child: SizedBox(
                        width: 315,
                        height: 34,
                        child: ElevatedButton(
                          onPressed: controller.saveToAlbum,
                          style:
                              ElevatedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                elevation: 0,
                                backgroundColor: Colors.transparent,
                              ).copyWith(
                                backgroundColor:
                                    MaterialStateProperty.resolveWith<Color>(
                                      (Set<MaterialState> states) =>
                                          Colors.transparent,
                                    ),
                                shadowColor: MaterialStateProperty.all(
                                  Colors.transparent,
                                ),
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
                              child: Text(
                                "保存到相册",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('邀请好友', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
