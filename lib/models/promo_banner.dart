import '../core/config/api_config.dart';

/// Allowed Banner.ActionType string values matching Domain/Constants/BannerActionTypes.cs.
class PromoBannerActionTypes {
  PromoBannerActionTypes._();

  static const String none = 'None';
  static const String category = 'Category';
  static const String product = 'Product';
}

/// Home promotional banner matching Application/DTOs/BannerDto.cs.
/// Named PromoBanner to avoid colliding with Flutter's material Banner widget.
class PromoBanner {
  const PromoBanner({
    required this.id,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.actionType = PromoBannerActionTypes.none,
    this.targetId,
    this.sortOrder = 0,
    this.isActive = true,
  });

  final int id;
  final String title;
  final String? subtitle;
  final String imageUrl;
  final String actionType;
  final int? targetId;
  final int sortOrder;
  final bool isActive;

  String? get resolvedImageUrl => ApiConfig.resolveImageUrl(imageUrl);

  bool get isCategoryAction =>
      actionType == PromoBannerActionTypes.category &&
      targetId != null &&
      targetId! > 0;

  bool get isProductAction =>
      actionType == PromoBannerActionTypes.product &&
      targetId != null &&
      targetId! > 0;

  bool get isTappable => isCategoryAction || isProductAction;

  factory PromoBanner.fromJson(Map<String, dynamic> json) {
    final rawSubtitle = json['subtitle'] as String?;
    return PromoBanner(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String? ?? '').trim(),
      subtitle: rawSubtitle != null && rawSubtitle.trim().isNotEmpty
          ? rawSubtitle.trim()
          : null,
      imageUrl: (json['imageUrl'] as String? ?? '').trim(),
      actionType: (json['actionType'] as String? ?? PromoBannerActionTypes.none)
          .trim(),
      targetId: (json['targetId'] as num?)?.toInt(),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}
