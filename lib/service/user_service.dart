import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/user.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/service/auth_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_service.g.dart';

class UserService extends GetxService {
  var user = User().obs;
  late Box box;
  final AuthService authService = Get.find<AuthService>();
  Logger logger = Logger();

  Future<UserService> init() async {
    box = await Hive.openBox('user_box');

    user.value = User.fromJson(getUserMap());
    box.listenable(keys: ['user']).addListener(() {
      user.value = User.fromJson(getUserMap());
    });
    return this;
  } 

  Map<String, dynamic> getUserMap() {
    return Map<String, dynamic>.from(box.get('user') ?? {});
  }

  /// 同步用户信息
  Future<void> syncUserInfo() async {
    try {
      if (!authService.isLogin.value) {
        return;
      }   
      var data = await UserApi.getCurrentUser();
      var userInfo = await UserApi.getUserInfo();
      data['collectCount'] = userInfo['collectCount'];
      data['coupon_num'] = userInfo['coupon_num'];
      data['visit_num'] = userInfo['couvisit_numpon_num'];

      user.value = User.fromJson(data ?? {});
      await box.put('user', user.value.toJson());

      ///打印门店 ID
      logger.d("门店 ID: ${user.value.belongStoreId}");
    } catch (e) {
      showError(e, "同步用户信息失败");
    }
  }

  /// 清除用户信息
  Future<void> clear() async {
    await box.delete('user');
    user.value = User();
  }
}

@HiveType(typeId: 1)
@JsonSerializable()
class User {
  @HiveField(1)
  @JsonKey(name: "uid")
  int? uid;
  @HiveField(3)
  @JsonKey(name: "real_name")
  String? realName;
  @HiveField(5)
  @JsonKey(name: "birthday")
  int? birthday;
  @HiveField(7)
  @JsonKey(name: "card_id")
  String? cardId;
  @HiveField(9)
  @JsonKey(name: "partner_id")
  int? partnerId;
  @HiveField(11)
  @JsonKey(name: "group_id")
  int? groupId;
  @HiveField(13)
  @JsonKey(name: "nickname")
  String? nickname;
  @HiveField(15)
  @JsonKey(name: "avatar")
  String? avatar;
  @HiveField(17)
  @JsonKey(name: "phone")
  String? phone;
  @HiveField(19)
  @JsonKey(name: "now_money")
  String? nowMoney;
  @HiveField(21)
  @JsonKey(name: "integral")
  int? integral;
  @HiveField(23)
  @JsonKey(name: "sign_num")
  int? signNum;
  @HiveField(25)
  @JsonKey(name: "level")
  int? level;
  @HiveField(27)
  @JsonKey(name: "spread_uid")
  int? spreadUid;
  @HiveField(29)
  @JsonKey(name: "spread_time")
  int? spreadTime;
  @HiveField(31)
  @JsonKey(name: "user_type")
  String? userType;
  @HiveField(33)
  @JsonKey(name: "is_promoter")
  int? isPromoter;
  @HiveField(35)
  @JsonKey(name: "pay_count")
  int? payCount;
  @HiveField(37)
  @JsonKey(name: "spread_count")
  int? spreadCount;
  @HiveField(39)
  @JsonKey(name: "addres")
  String? addres;
  @HiveField(40)
  @JsonKey(name: "belong_store_id")
  int? belongStoreId;
  @HiveField(41)
  @JsonKey(name: "collect_count")
  int? collectCount;
  @HiveField(43)
  @JsonKey(name: "coupon_num")
  int? couponNum;
  @HiveField(45)
  @JsonKey(name: "visit_num")
  int? visitNum;
  @HiveField(46)
  @JsonKey(name: "store_name")
  String? storeName;

  @HiveField(47)
  @JsonKey(name: "is_anchor")
  int? is_anchor;
  @HiveField(48)
  @JsonKey(name: "is_store")
  int? is_store;
  @HiveField(49)
  @JsonKey(name: "userSig")
  String? userSig;
  User({
    this.uid,
    this.realName,
    this.birthday,
    this.cardId,
    this.partnerId,
    this.groupId,
    this.nickname,
    this.avatar,
    this.phone,
    this.nowMoney,
    this.integral,
    this.signNum,
    this.level,
    this.spreadUid,
    this.spreadTime,
    this.userType,
    this.isPromoter,
    this.payCount,
    this.spreadCount,
    this.addres,
    this.belongStoreId,
    this.collectCount,
    this.couponNum,
    this.visitNum,
    this.storeName,
    this.is_anchor,
    this.is_store,
    this.userSig,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);
}
