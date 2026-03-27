import 'controler.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/category_tag_list.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ReplyView extends GetView<ReplyController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: EdgeInsets.all(12),
            child: Column(
              children: [
                Text('商品评价'),
                SizedBox(height: 12),
                GetBuilder<ReplyController>(
                  builder: (controller) {
                    return Row(
                      children: [
                        GestureDetector(
                          onTap: () => controller.changeType(0),
                          child: CategoryTagItem(
                            label:
                                '全部评价(${controller.config['sum_count'] ?? 0})',
                            select: controller.type == 0,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => controller.changeType(1),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: CategoryTagItem(
                              label:
                                  '好评(${controller.config['good_count'] ?? 0})',
                              select: controller.type == 1,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => controller.changeType(2),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: CategoryTagItem(
                              label:
                                  '中评(${controller.config['in_count'] ?? 0})',
                              select: controller.type == 2,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => controller.changeType(3),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: CategoryTagItem(
                              label:
                                  '差评(${controller.config['poor_count'] ?? 0})',
                              select: controller.type == 3,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: SmartRefresher(
              controller: controller.refreshController,
              onRefresh: controller.onRefresh,
              onLoading: controller.onLoading,
              enablePullDown: true,
              enablePullUp: true,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 12),
                    GetBuilder<ReplyController>(
                      builder: (controller) {
                        if (controller.list.isEmpty) {
                          return Column(
                            children: [
                              SizedBox(height: 100),
                              Assets.images.common.empty.image(
                                width: 200,
                                height: 200,
                              ),
                              Text('暂无评价'),
                            ],
                          );
                        }
                        return ListView.builder(
                          itemCount: controller.list.length,
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          physics: NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            var item = controller.list[index];
                            var pics = item['pics'] ?? [];
                            return Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundImage:
                                            CachedNetworkImageProvider(
                                              item['avatar'],
                                            ),
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        "${item['nickname']}",
                                        style: TextStyle(fontSize: 12),
                                      ),
                                      SizedBox(width: 12),
                                      SizedBox(
                                        width: 80,
                                        child: RatingBar.builder(
                                          itemSize: 12,
                                          initialRating: double.parse(
                                            item['star'] ?? '0',
                                          ),
                                          minRating: 1,
                                          maxRating: 5,

                                          direction: Axis.horizontal,
                                          allowHalfRating: true,
                                          tapOnlyMode: true,
                                          itemCount: 5,
                                          itemPadding: EdgeInsets.symmetric(
                                            horizontal: 1.0,
                                          ),
                                          itemBuilder: (context, _) => Icon(
                                            Icons.star,
                                            color: Colors.amber,
                                          ),
                                          onRatingUpdate: (rating) {},
                                        ),
                                      ),
                                      Spacer(),
                                      Text(
                                        "${item['add_time']}",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    "${item['comment']}",
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  Builder(
                                    builder: (context) {
                                      if (item.isEmpty) {
                                        return SizedBox.shrink();
                                      }
                                      return GridView.builder(
                                        padding: EdgeInsets.zero,
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 3,
                                              childAspectRatio: 1.0,
                                            ),
                                        itemCount: pics.length,
                                        shrinkWrap: true,
                                        physics: NeverScrollableScrollPhysics(),
                                        itemBuilder: (context, index) {
                                          return GestureDetector(
                                            onTap: () {
                                              _previewImages(context, pics, index);
                                            },
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(6),
                                              child: CachedNetworkImage(
                                            imageUrl: pics[index],
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _previewImages(BuildContext context, List<dynamic> pics, int initialIndex) {
    final imageList = pics.map((e) => e.toString()).toList();
    if (imageList.isEmpty) return;

    showDialog(
      context: context,
      barrierColor: Colors.black,
      builder: (_) {
        return _ImagePreviewDialog(
          images: imageList,
          initialIndex: initialIndex,
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      elevation: 0,
      title: Text('商品评价', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}

class _ImagePreviewDialog extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _ImagePreviewDialog({
    required this.images,
    required this.initialIndex,
  });

  @override
  State<_ImagePreviewDialog> createState() => _ImagePreviewDialogState();
}

class _ImagePreviewDialogState extends State<_ImagePreviewDialog> {
  late final PageController _pageController;
  final TransformationController _transformationController =
      TransformationController();
  late int _currentIndex;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    if (_isZoomed) {
      _transformationController.value = Matrix4.identity();
      _isZoomed = false;
    } else {
      _transformationController.value = Matrix4.identity()..scale(2.5);
      _isZoomed = true;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            onPageChanged: (index) {
              _transformationController.value = Matrix4.identity();
              _isZoomed = false;
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => Get.back(),
                onDoubleTap: _toggleZoom,
                child: InteractiveViewer(
                  transformationController: _transformationController,
                  minScale: 1,
                  maxScale: 4,
                  child: Center(
                    child: CachedNetworkImage(
                      imageUrl: widget.images[index],
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 12,
            child: IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
            ),
          ),
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 24,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${_currentIndex + 1}/${widget.images.length}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
