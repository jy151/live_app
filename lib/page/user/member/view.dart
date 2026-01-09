// import 'package:get/get.dart';
// import 'package:flutter/material.dart';
// import 'package:live/wigets/goods.dart';
// import 'package:waterfall_flow/waterfall_flow.dart';
// import 'package:pull_to_refresh/pull_to_refresh.dart';
// import 'package:live/page/user/member/controller.dart';
// import 'package:live/wigets/scroll_fade_header_scaffold.dart';

// class MemberView extends StatefulWidget {
//   const MemberView({super.key});

//   @override
//   State<MemberView> createState() => _MemberViewState();
// }

// class _MemberViewState extends State<MemberView> {
//   final MemberController controller = Get.find();

//   @override
//   Widget build(BuildContext context) {
//     return ScrollFadeHeaderScaffold(
//       title: '会员中心',
//       backgroundColor: const Color(0xff14141c),
//       appBarInitialColor: Colors.transparent,
//       appBarCollapsedColor: Colors.white,
//       leadingInitialColor: Colors.white,
//       leadingCollapsedColor: Colors.black,
//       titleInitialColor: Colors.white,
//       titleCollapsedColor: Colors.black,
//       actions: [
//         IconButton(
//           icon: const Icon(Icons.more_vert),
//           color: Colors.white,
//           onPressed: () {},
//         ),
//       ],
//       body: SmartRefresher(
//         key: const ValueKey('member_refresher'),
//         controller: controller.refreshController,
//         onRefresh: controller.onRefresh,
//         onLoading: controller.onLoading,
//         enablePullDown: true,
//         enablePullUp: true,
//         child: CustomScrollView(
//           slivers: [
//             // 会员信息区域
//             SliverToBoxAdapter(child: _buildMemberInfoSection()),
//             // 商品列表区域
//             GetBuilder<MemberController>(
//               builder: (controller) {
//                 return SliverToBoxAdapter(
//                   child: LayoutBuilder(
//                     builder: (context, constraints) {
//                       // 计算可用高度：屏幕高度 - 状态栏 - AppBar - 会员信息区域高度
//                       final screenHeight = MediaQuery.of(context).size.height;
//                       final statusBarHeight = MediaQuery.of(
//                         context,
//                       ).padding.top;
//                       final appBarHeight = kToolbarHeight;
//                       final memberInfoHeight = 500.0; // 估算会员信息区域高度
//                       final minContentHeight =
//                           screenHeight -
//                           statusBarHeight -
//                           appBarHeight -
//                           memberInfoHeight;

//                       return Container(
//                         width: Get.width,
//                         constraints: BoxConstraints(
//                           minHeight: minContentHeight > 0
//                               ? minContentHeight
//                               : 0,
//                         ),
//                         decoration: const BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.only(
//                             topLeft: Radius.circular(10),
//                             topRight: Radius.circular(10),
//                           ),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Padding(
//                               padding: EdgeInsets.all(12),
//                               child: Text(
//                                 "精选好物",
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                             ),
//                             SizedBox(
//                               height: minContentHeight > 0
//                                   ? minContentHeight - 12 - 16 - 12
//                                   : null,
//                               child: WaterfallFlow.builder(
//                                 padding: EdgeInsets.zero,
//                                 shrinkWrap: true,
//                                 physics: const NeverScrollableScrollPhysics(),
//                                 itemCount: controller.state.goodsList.length,
//                                 gridDelegate:
//                                     const SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
//                                       crossAxisCount: 2,
//                                       crossAxisSpacing: 5.0,
//                                       mainAxisSpacing: 5.0,
//                                     ),
//                                 itemBuilder: (BuildContext context, int index) {
//                                   return GoodsItem(
//                                     item: controller.state.goodsList[index],
//                                   );
//                                 },
//                               ),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// ===== 会员信息区域 =====
//   Widget _buildMemberInfoSection() {
//     return Container(
//       width: Get.width,
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [
//             const Color(0xff14141c),
//             const Color(0xff14141c).withOpacity(0.9),
//           ],
//         ),
//       ),
//       child: Column(
//         children: [
//           // 安全区域顶部间距
//           SizedBox(height: MediaQuery.of(context).padding.top + kToolbarHeight),
//           // 会员等级指示器
//           _buildLevelIndicator(),
//           const SizedBox(height: 20),
//           // 用户信息卡片和V1徽章
//           _buildUserInfoCard(),
//           const SizedBox(height: 30),
//           // V1专享会员特权
//           _buildPrivilegesSection(),
//           const SizedBox(height: 20),
//         ],
//       ),
//     );
//   }

//   /// ===== 会员等级指示器 =====
//   Widget _buildLevelIndicator() {
//     return GetBuilder<MemberController>(
//       builder: (controller) {
//         final currentLevel = 'V1青铜';
//         final nextLevel = 'V2';
//         final progress = 0.3; // 进度值，可以根据实际数据调整

//         return Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Column(
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     currentLevel,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                   Text(
//                     nextLevel,
//                     style: const TextStyle(
//                       color: Colors.white70,
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Stack(
//                 children: [
//                   Container(
//                     height: 4,
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//                   FractionallySizedBox(
//                     widthFactor: progress,
//                     child: Container(
//                       height: 4,
//                       decoration: BoxDecoration(
//                         color: const Color(0xff864F2B),
//                         borderRadius: BorderRadius.circular(2),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   /// ===== 用户信息卡片和V1徽章 =====
//   Widget _buildUserInfoCard() {
//     return GetBuilder<MemberController>(
//       builder: (controller) {
//         final vipColor =
//             controller.state.vipStyles[controller.state.currentIndex]['color']
//                 as Color;

//         return Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // 左侧用户信息
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           width: 48,
//                           height: 48,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             color: Colors.grey.withOpacity(0.3),
//                           ),
//                           child: const Icon(
//                             Icons.person,
//                             color: Colors.white70,
//                             size: 28,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text(
//                               "六六",
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               "青铜会员",
//                               style: TextStyle(
//                                 color: Colors.white.withOpacity(0.8),
//                                 fontSize: 13,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 20),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 20,
//                         vertical: 10,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Text(
//                         "待解锁",
//                         style: TextStyle(
//                           color: vipColor,
//                           fontSize: 13,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               // 右侧V1徽章（带底座效果）
//               Stack(
//                 alignment: Alignment.bottomCenter,
//                 children: [
//                   // 底座
//                   Container(
//                     width: 70,
//                     height: 20,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(10),
//                       gradient: LinearGradient(
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                         colors: [
//                           vipColor.withOpacity(0.4),
//                           vipColor.withOpacity(0.1),
//                         ],
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: vipColor.withOpacity(0.3),
//                           blurRadius: 15,
//                           spreadRadius: 2,
//                         ),
//                       ],
//                     ),
//                   ),
//                   // 徽章主体
//                   Container(
//                     width: 80,
//                     height: 80,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       gradient: RadialGradient(
//                         colors: [vipColor, vipColor.withOpacity(0.8)],
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: vipColor.withOpacity(0.5),
//                           blurRadius: 20,
//                           spreadRadius: 5,
//                         ),
//                       ],
//                     ),
//                     child: const Center(
//                       child: Text(
//                         "V1",
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 24,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   /// ===== V1专享会员特权 =====
//   Widget _buildPrivilegesSection() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "V1专享会员特权",
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               // 推荐特权卡片
//               Expanded(
//                 child: _buildPrivilegeCard(
//                   icon: Icons.check_circle,
//                   iconColor: Colors.yellow,
//                   title: "推荐特权",
//                   subtitle: "专属标志",
//                   description: "基础特权大礼包",
//                 ),
//               ),
//               const SizedBox(width: 12),
//               // 敬请期待卡片
//               Expanded(
//                 child: _buildPrivilegeCard(
//                   icon: Icons.more_horiz,
//                   iconColor: Colors.grey,
//                   title: "敬请期待",
//                   subtitle: "敬请期待",
//                   description: "会员权益更新中",
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   /// ===== 特权卡片 =====
//   Widget _buildPrivilegeCard({
//     required IconData icon,
//     required Color iconColor,
//     required String title,
//     required String subtitle,
//     required String description,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 48,
//             height: 48,
//             decoration: BoxDecoration(shape: BoxShape.circle, color: iconColor),
//             child: Icon(icon, color: Colors.white, size: 24),
//           ),
//           const SizedBox(height: 12),
//           Text(
//             title,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             subtitle,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.7),
//               fontSize: 12,
//             ),
//           ),
//           const SizedBox(height: 2),
//           Text(
//             description,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.5),
//               fontSize: 10,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
