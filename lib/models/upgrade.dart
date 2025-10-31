class UpgradeRecommendation {
  final String id;
  final String componentType; // CPU, GPU, RAM, STORAGE
  final String oldModel;
  final String newModel;
  final int gainPercent;
  final double price;
  final String priceRange; // budget, mid, high, premium
  final String description;
  final String link;

  UpgradeRecommendation({
    required this.id,
    required this.componentType,
    required this.oldModel,
    required this.newModel,
    required this.gainPercent,
    required this.price,
    required this.priceRange,
    required this.description,
    required this.link,
  });

  factory UpgradeRecommendation.fromJson(Map<String, dynamic> json) {
    return UpgradeRecommendation(
      id: json['_id'] ?? '',
      componentType: json['componentType'] ?? 'GPU',
      oldModel: json['oldModel'] ?? '',
      newModel: json['newModel'] ?? '',
      gainPercent: json['gainPercent'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      priceRange: json['priceRange'] ?? 'mid',
      description: json['description'] ?? '',
      link: json['link'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'componentType': componentType,
      'oldModel': oldModel,
      'newModel': newModel,
      'gainPercent': gainPercent,
      'price': price,
      'priceRange': priceRange,
      'description': description,
      'link': link,
    };
  }
}

class ComponentAnalysis {
  final String current;
  final int level;
  final bool needsUpgrade;
  final int priority;

  ComponentAnalysis({
    required this.current,
    required this.level,
    required this.needsUpgrade,
    required this.priority,
  });

  factory ComponentAnalysis.fromJson(Map<String, dynamic> json) {
    return ComponentAnalysis(
      current: json['current']?.toString() ?? '',
      level: json['level'] ?? 0,
      needsUpgrade: json['needsUpgrade'] ?? false,
      priority: json['priority'] ?? 0,
    );
  }
}

class SystemAnalysis {
  final ComponentAnalysis cpu;
  final ComponentAnalysis gpu;
  final ComponentAnalysis ram;
  final ComponentAnalysis storage;
  final Map<String, List<UpgradeRecommendation>> recommendations;
  final String? weakestComponent;

  SystemAnalysis({
    required this.cpu,
    required this.gpu,
    required this.ram,
    required this.storage,
    required this.recommendations,
    this.weakestComponent,
  });

  factory SystemAnalysis.fromJson(Map<String, dynamic> json) {
    final recsJson = json['recommendations'] ?? {};
    final recommendations = <String, List<UpgradeRecommendation>>{};

    recsJson.forEach((key, value) {
      if (value is List) {
        recommendations[key] = value
            .map((item) => UpgradeRecommendation.fromJson(item))
            .toList();
      }
    });

    return SystemAnalysis(
      cpu: ComponentAnalysis.fromJson(json['analysis']?['cpu'] ?? {}),
      gpu: ComponentAnalysis.fromJson(json['analysis']?['gpu'] ?? {}),
      ram: ComponentAnalysis.fromJson(json['analysis']?['ram'] ?? {}),
      storage: ComponentAnalysis.fromJson(json['analysis']?['storage'] ?? {}),
      recommendations: recommendations,
      weakestComponent: json['weakestComponent'],
    );
  }
}
