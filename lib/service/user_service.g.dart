// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_service.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
  uid: (json['uid'] as num?)?.toInt(),
  realName: json['real_name'] as String?,
  birthday: (json['birthday'] as num?)?.toInt(),
  cardId: json['card_id'] as String?,
  partnerId: (json['partner_id'] as num?)?.toInt(),
  groupId: (json['group_id'] as num?)?.toInt(),
  nickname: json['nickname'] as String?,
  avatar: json['avatar'] as String?,
  phone: json['phone'] as String?,
  nowMoney: json['now_money'] as String?,
  integral: (json['integral'] as num?)?.toInt(),
  signNum: (json['sign_num'] as num?)?.toInt(),
  level: (json['level'] as num?)?.toInt(),
  spreadUid: (json['spread_uid'] as num?)?.toInt(),
  spreadTime: (json['spread_time'] as num?)?.toInt(),
  userType: json['user_type'] as String?,
  isPromoter: (json['is_promoter'] as num?)?.toInt(),
  payCount: (json['pay_count'] as num?)?.toInt(),
  spreadCount: (json['spread_count'] as num?)?.toInt(),
  addres: json['addres'] as String?,
  belongStoreId: (json['belong_store_id'] as num?)?.toInt(),
  collectCount: (json['collect_count'] as num?)?.toInt(),
  couponNum: (json['coupon_num'] as num?)?.toInt(),
  visitNum: (json['visit_num'] as num?)?.toInt(),
  storeName: json['store_name'] as String?,
  is_anchor: (json['is_anchor'] as num?)?.toInt(),
  is_store: (json['is_store'] as num?)?.toInt(),
  userSig: json['userSig'] as String?,
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'uid': instance.uid,
  'real_name': instance.realName,
  'birthday': instance.birthday,
  'card_id': instance.cardId,
  'partner_id': instance.partnerId,
  'group_id': instance.groupId,
  'nickname': instance.nickname,
  'avatar': instance.avatar,
  'phone': instance.phone,
  'now_money': instance.nowMoney,
  'integral': instance.integral,
  'sign_num': instance.signNum,
  'level': instance.level,
  'spread_uid': instance.spreadUid,
  'spread_time': instance.spreadTime,
  'user_type': instance.userType,
  'is_promoter': instance.isPromoter,
  'pay_count': instance.payCount,
  'spread_count': instance.spreadCount,
  'addres': instance.addres,
  'belong_store_id': instance.belongStoreId,
  'collect_count': instance.collectCount,
  'coupon_num': instance.couponNum,
  'visit_num': instance.visitNum,
  'store_name': instance.storeName,
  'is_anchor': instance.is_anchor,
  'is_store': instance.is_store,
  'userSig': instance.userSig,
};
