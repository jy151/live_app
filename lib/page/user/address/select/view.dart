import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/router/app_routers.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/user/address/select/controller.dart';

class AddressSelectView extends GetView<AddressSelectController> {
  const AddressSelectView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AddressSelectController>(
      builder: (controller) {
        final addressList = controller.state.addressList;
        return Container(
          height: Get.height * 0.7,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              Divider(height: 1, color: Color(0xffF1F1F1)),
              Expanded(
                child: addressList.isEmpty
                    ? _buildEmpty()
                    : _buildList(context, addressList),
              ),
              Divider(height: 1, color: Color(0xffF1F1F1)),
              _buildBottomButton(context),
              SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Center(
              child: Text(
                "选择地址",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Get.back(),
            child: Icon(Icons.close, size: 22, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, List<dynamic> list) {
    return SmartRefresher(
      onRefresh: controller.onRefresh,
      onLoading: controller.onLoading,
      enablePullDown: false,
      enablePullUp: true,
      controller: controller.refreshController,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemBuilder: (context, index) {
          final item = list[index] as Map<String, dynamic>;
          final int itemId = item['id'] ?? 0;
          final bool isSelected = itemId == controller.state.selectId;
          return GestureDetector(
            onTap: () {
              controller.selectAddress(item);
            },
            child: Container(
              decoration: BoxDecoration(
                color: isSelected
                    ? Color(0xffFDF2E6)
                    : Color.fromRGBO(248, 248, 248, 1),
                borderRadius: BorderRadius.circular(10),
              ),
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['detail'] ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 6),
                  Text(
                    "${item['province'] ?? ''} ${item['city'] ?? ''} ${item['district'] ?? ''}",
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    "${item['real_name'] ?? ''}  ${item['phone'] ?? ''}",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => SizedBox(height: 10),
        itemCount: list.length,
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Text("暂无地址", style: TextStyle(color: Colors.grey)),
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xffC66518),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () => controller.toDetail(),
          child: Text(
            "创建新地址",
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
