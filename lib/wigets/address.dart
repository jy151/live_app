import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flutter/material.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/service/app_service.dart';

/// 地址选择结果
class AddressSelectResult {
  final String? province;
  final String? city;
  final String? district;
  final String? street;
  final int? cityId;

  AddressSelectResult({
    this.province,
    this.city,
    this.district,
    this.street,
    this.cityId,
  });

  /// 转换为 Map 格式
  Map<String, dynamic> toMap() {
    return {
      'province': province ?? '',
      'city': city ?? '',
      'district': district ?? '',
      'street': street ?? '',
      'city_id': cityId,
    };
  }

  String get fullAddress {
    List<String> parts = [];
    if (province != null && province!.isNotEmpty) parts.add(province!);
    if (city != null && city!.isNotEmpty) parts.add(city!);
    if (district != null && district!.isNotEmpty) parts.add(district!);
    if (street != null && street!.isNotEmpty) parts.add(street!);
    return parts.join(' ');
  }
}

/// 显示省市区选择器
/// [initialProvinceId] 初始选中的省份ID
/// [initialCityId] 初始选中的城市ID
/// [initialDistrictId] 初始选中的区ID
/// [initialStreetId] 初始选中的街道ID
/// [initialProvinceName] 初始选中的省份名称（优先使用）
/// [initialCityName] 初始选中的城市名称（优先使用）
/// [initialDistrictName] 初始选中的区名称（优先使用）
/// [initialStreetName] 初始选中的街道名称（优先使用）
/// [onConfirm] 确认回调
/// [onCancel] 取消回调
Future<AddressSelectResult?> showCitySelect(
  BuildContext context, {
  int? initialProvinceId,
  int? initialCityId,
  int? initialDistrictId,
  int? initialStreetId,
  String? initialProvinceName,
  String? initialCityName,
  String? initialDistrictName,
  String? initialStreetName,
  Function(AddressSelectResult)? onConfirm,
  Function()? onCancel,
}) async {
  AppService appService = Get.find<AppService>();
  var data = appService.getCityData();
  Logger logger = Logger();
  logger.d("城市数据: $data");

  if (data == null || (data is List && data.isEmpty)) {
    return null;
  }

  return showAppBottomSheet<AddressSelectResult>(
    context,
    CitySelectWidget(
      data: data,
      initialProvinceId: initialProvinceId,
      initialCityId: initialCityId,
      initialDistrictId: initialDistrictId,
      initialProvinceName: initialProvinceName,
      initialCityName: initialCityName,
      initialDistrictName: initialDistrictName,
      onConfirm: onConfirm,
      onCancel: onCancel,
    ),
  );
}

/// 省市区选择器组件
class CitySelectWidget extends StatefulWidget {
  final dynamic data;
  final int? initialProvinceId;
  final int? initialCityId;
  final int? initialDistrictId;
  final int? initialStreetId;
  final String? initialProvinceName;
  final String? initialCityName;
  final String? initialDistrictName;
  final String? initialStreetName;
  final Function(AddressSelectResult)? onConfirm;
  final Function()? onCancel;

  const CitySelectWidget({
    Key? key,
    required this.data,
    this.initialProvinceId,
    this.initialCityId,
    this.initialDistrictId,
    this.initialStreetId,
    this.initialProvinceName,
    this.initialCityName,
    this.initialDistrictName,
    this.initialStreetName,
    this.onConfirm,
    this.onCancel,
  }) : super(key: key);

  @override
  State<CitySelectWidget> createState() => _CitySelectWidgetState();
}

class _CitySelectWidgetState extends State<CitySelectWidget> {
  List<dynamic> provinces = [];
  List<dynamic> cities = [];
  List<dynamic> districts = [];
  List<dynamic> streets = [];

  Map<String, dynamic>? selectedProvince;
  Map<String, dynamic>? selectedCity;
  Map<String, dynamic>? selectedDistrict;
  Map<String, dynamic>? selectedStreet;

  final ScrollController provinceController = ScrollController();
  final ScrollController cityController = ScrollController();
  final ScrollController districtController = ScrollController();
  final ScrollController streetController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initData();
  }

  /// 通过名称查找项
  Map<String, dynamic>? _findItemByName(List<dynamic> items, String? name) {
    if (name == null || name.isEmpty || items.isEmpty) {
      return null;
    }
    try {
      final found = items.where(
        (item) => (item['name'] ?? '').toString().trim() == name.trim(),
      );
      if (found.isNotEmpty) {
        final item = found.first;
        return Map<String, dynamic>.from(item as Map);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 通过ID查找项
  Map<String, dynamic>? _findItemById(List<dynamic> items, int? id) {
    if (id == null || items.isEmpty) {
      return null;
    }
    try {
      final found = items.where(
        (item) => item['id'] == id || item['city_id'] == id,
      );
      if (found.isNotEmpty) {
        final item = found.first;
        return Map<String, dynamic>.from(item as Map);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  void _initData() {
    // 解析数据
    if (widget.data is List) {
      provinces = widget.data as List;
    } else {
      provinces = [];
    }

    // 初始化选中项 - 优先使用名称，其次使用ID，都没有则选第一个
    if (provinces.isNotEmpty) {
      // 优先使用名称查找
      if (widget.initialProvinceName != null &&
          widget.initialProvinceName!.isNotEmpty) {
        selectedProvince = _findItemByName(
          provinces,
          widget.initialProvinceName,
        );
      }
      // 如果名称找不到，使用ID查找
      if (selectedProvince == null && widget.initialProvinceId != null) {
        selectedProvince = _findItemById(provinces, widget.initialProvinceId);
      }
      // 如果都找不到，选第一个
      if (selectedProvince == null) {
        selectedProvince = Map<String, dynamic>.from(provinces[0] as Map);
      }
    }

    if (selectedProvince != null) {
      cities = selectedProvince!['children'] ?? [];
      if (cities.isNotEmpty) {
        // 优先使用名称查找
        if (widget.initialCityName != null &&
            widget.initialCityName!.isNotEmpty) {
          selectedCity = _findItemByName(cities, widget.initialCityName);
        }
        // 如果名称找不到，使用ID查找
        if (selectedCity == null && widget.initialCityId != null) {
          selectedCity = _findItemById(cities, widget.initialCityId);
        }
        // 如果都找不到，选第一个
        if (selectedCity == null) {
          selectedCity = Map<String, dynamic>.from(cities[0] as Map);
        }
      }

      if (selectedCity != null) {
        districts = selectedCity!['children'] ?? [];
        if (districts.isNotEmpty) {
          // 优先使用名称查找
          if (widget.initialDistrictName != null &&
              widget.initialDistrictName!.isNotEmpty) {
            selectedDistrict = _findItemByName(
              districts,
              widget.initialDistrictName,
            );
          }
          // 如果名称找不到，使用ID查找
          if (selectedDistrict == null && widget.initialDistrictId != null) {
            selectedDistrict = _findItemById(
              districts,
              widget.initialDistrictId,
            );
          }
          // 如果都找不到，选第一个
          if (selectedDistrict == null) {
            selectedDistrict = Map<String, dynamic>.from(districts[0] as Map);
          }

          if (selectedDistrict != null) {
            streets = selectedDistrict!['children'] ?? [];
            if (streets.isNotEmpty) {
              // 优先使用名称查找
              if (widget.initialStreetName != null &&
                  widget.initialStreetName!.isNotEmpty) {
                selectedStreet = _findItemByName(
                  streets,
                  widget.initialStreetName,
                );
              }
              // 如果名称找不到，使用ID查找
              if (selectedStreet == null && widget.initialStreetId != null) {
                selectedStreet = _findItemById(streets, widget.initialStreetId);
              }
              // 如果都找不到，选第一个
              if (selectedStreet == null) {
                selectedStreet = Map<String, dynamic>.from(streets[0] as Map);
              }
            }
          }
        }
      }
    }

    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelected();
    });
  }

  void _scrollToSelected() {
    if (selectedProvince != null) {
      int? index = _findIndexByIdOrName(
        provinces,
        selectedProvince!['id'],
        selectedProvince!['city_id'],
        selectedProvince!['name'],
      );
      if (index != null && index >= 0) {
        _scrollToIndex(provinceController, index);
      }
    }
    if (selectedCity != null) {
      int? index = _findIndexByIdOrName(
        cities,
        selectedCity!['id'],
        selectedCity!['city_id'],
        selectedCity!['name'],
      );
      if (index != null && index >= 0) {
        _scrollToIndex(cityController, index);
      }
    }
    if (selectedDistrict != null) {
      int? index = _findIndexByIdOrName(
        districts,
        selectedDistrict!['id'],
        selectedDistrict!['city_id'],
        selectedDistrict!['name'],
      );
      if (index != null && index >= 0) {
        _scrollToIndex(districtController, index);
      }
    }
    if (selectedStreet != null && streets.isNotEmpty) {
      int? index = _findIndexByIdOrName(
        streets,
        selectedStreet!['id'],
        selectedStreet!['city_id'],
        selectedStreet!['name'],
      );
      if (index != null && index >= 0) {
        _scrollToIndex(streetController, index);
      }
    }
  }

  /// 通过ID或名称查找索引
  int? _findIndexByIdOrName(
    List<dynamic> items,
    dynamic id,
    dynamic cityId,
    dynamic name,
  ) {
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if ((id != null && (item['id'] == id || item['city_id'] == id)) ||
          (cityId != null &&
              (item['id'] == cityId || item['city_id'] == cityId)) ||
          (name != null &&
              (item['name'] ?? '').toString() == name.toString())) {
        return i;
      }
    }
    return null;
  }

  void _scrollToIndex(ScrollController controller, int index) {
    if (controller.hasClients) {
      double itemHeight = 50.0;
      double targetOffset = index * itemHeight;
      controller.animateTo(
        targetOffset,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _onProvinceSelected(Map<String, dynamic> province) {
    setState(() {
      selectedProvince = province;
      cities = province['children'] ?? [];
      selectedCity = cities.isNotEmpty
          ? Map<String, dynamic>.from(cities[0] as Map)
          : null;
      districts = [];
      selectedDistrict = null;
      streets = [];
      selectedStreet = null;

      if (selectedCity != null) {
        districts = selectedCity!['children'] ?? [];
        selectedDistrict = districts.isNotEmpty
            ? Map<String, dynamic>.from(districts[0] as Map)
            : null;

        if (selectedDistrict != null) {
          streets = selectedDistrict!['children'] ?? [];
          selectedStreet = streets.isNotEmpty
              ? Map<String, dynamic>.from(streets[0] as Map)
              : null;
        }
      }
    });
  }

  void _onCitySelected(Map<String, dynamic> city) {
    setState(() {
      selectedCity = city;
      districts = city['children'] ?? [];
      selectedDistrict = districts.isNotEmpty
          ? Map<String, dynamic>.from(districts[0] as Map)
          : null;
      streets = [];
      selectedStreet = null;

      if (selectedDistrict != null) {
        streets = selectedDistrict!['children'] ?? [];
        selectedStreet = streets.isNotEmpty
            ? Map<String, dynamic>.from(streets[0] as Map)
            : null;
      }
    });
  }

  void _onDistrictSelected(Map<String, dynamic> district) {
    setState(() {
      selectedDistrict = district;
      streets = district['children'] ?? [];
      selectedStreet = streets.isNotEmpty
          ? Map<String, dynamic>.from(streets[0] as Map)
          : null;
    });
  }

  void _onStreetSelected(Map<String, dynamic> street) {
    setState(() {
      selectedStreet = street;
    });
  }

  void _onConfirm() {
    final result = AddressSelectResult(
      province: selectedProvince?['name']?.toString(),
      city: selectedCity?['name']?.toString(),
      district: selectedDistrict?['name']?.toString(),
      street: selectedStreet?['name']?.toString(),
      cityId: selectedCity?['city_id'] ?? selectedCity?['id'],
    );

    if (widget.onConfirm != null) {
      widget.onConfirm!(result);
    }
    Navigator.of(context).pop(result);
  }

  void _onCancel() {
    if (widget.onCancel != null) {
      widget.onCancel!();
    }
    Navigator.of(context).pop();
  }

  Widget _buildPickerColumn({
    required List<dynamic> items,
    required Map<String, dynamic>? selectedItem,
    required Function(Map<String, dynamic>) onItemSelected,
    required ScrollController controller,
    String emptyText = '暂无数据',
  }) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            emptyText,
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ),
      );
    }

    return ListView.builder(
      controller: controller,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isSelected =
            selectedItem != null &&
            (item['id'] == selectedItem['id'] ||
                item['city_id'] == selectedItem['city_id']);

        return InkWell(
          onTap: () => onItemSelected(Map<String, dynamic>.from(item as Map)),
          child: Container(
            constraints: BoxConstraints(minHeight: 50),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: isSelected
                  ? Color(0xffFE6F09).withOpacity(0.1)
                  : Colors.transparent,
            ),
            child: Text(
              item['name'] ?? '',
              style: TextStyle(
                fontSize: 14,
                color: isSelected ? Color(0xffFE6F09) : Colors.black,
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
              ),
              maxLines: isSelected ? 10 : 10,
              overflow: isSelected
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              softWrap: true,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Get.height * 0.7,
      child: Column(
        children: [
          // 标题栏
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xffEBEBEB), width: 1),
              ),
            ),
            child: Row(
              children: [
                TextButton(
                  onPressed: _onCancel,
                  child: Text(
                    '取消',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
                Spacer(),
                Text(
                  '选择地区',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                Spacer(),
                TextButton(
                  onPressed: _onConfirm,
                  child: Text(
                    '确认',
                    style: TextStyle(color: Color(0xffFE6F09), fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
          // 选择器内容
          Expanded(
            child: Row(
              children: [
                // 省份选择
                Expanded(
                  flex: selectedProvince != null && cities.isNotEmpty ? 1 : 3,
                  child: _buildPickerColumn(
                    items: provinces,
                    selectedItem: selectedProvince,
                    onItemSelected: _onProvinceSelected,
                    controller: provinceController,
                    emptyText: '暂无省份',
                  ),
                ),
                // 城市选择
                if (selectedProvince != null && cities.isNotEmpty)
                  Container(width: 1, color: Color(0xffEBEBEB)),
                if (selectedProvince != null && cities.isNotEmpty)
                  Expanded(
                    flex: selectedCity != null && districts.isNotEmpty ? 1 : 2,
                    child: _buildPickerColumn(
                      items: cities,
                      selectedItem: selectedCity,
                      onItemSelected: _onCitySelected,
                      controller: cityController,
                      emptyText: '暂无城市',
                    ),
                  ),
                // 区选择
                if (selectedCity != null && districts.isNotEmpty)
                  Container(width: 1, color: Color(0xffEBEBEB)),
                if (selectedCity != null && districts.isNotEmpty)
                  Expanded(
                    flex: selectedDistrict != null && streets.isNotEmpty
                        ? 1
                        : 2,
                    child: _buildPickerColumn(
                      items: districts,
                      selectedItem: selectedDistrict,
                      onItemSelected: _onDistrictSelected,
                      controller: districtController,
                      emptyText: '暂无区县',
                    ),
                  ),
                // 街道选择
                if (selectedDistrict != null && streets.isNotEmpty)
                  Container(width: 1, color: Color(0xffEBEBEB)),
                if (selectedDistrict != null && streets.isNotEmpty)
                  Expanded(
                    child: _buildPickerColumn(
                      items: streets,
                      selectedItem: selectedStreet,
                      onItemSelected: _onStreetSelected,
                      controller: streetController,
                      emptyText: '暂无街道',
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    provinceController.dispose();
    cityController.dispose();
    districtController.dispose();
    streetController.dispose();
    super.dispose();
  }
}
