class AppSettings {
  final String language; // en, ar
  final bool notificationsEnabled;
  final bool pushNotificationsEnabled;
  final bool emailNotificationsEnabled;
  final bool orderNotifications;
  final bool paymentNotifications;
  final bool promotionalNotifications;
  final String theme; // light, dark, system
  final bool autoLoginEnabled;
  final String appVersion;
  final DateTime lastUpdated;

  AppSettings({
    required this.language,
    required this.notificationsEnabled,
    required this.pushNotificationsEnabled,
    required this.emailNotificationsEnabled,
    required this.orderNotifications,
    required this.paymentNotifications,
    required this.promotionalNotifications,
    required this.theme,
    required this.autoLoginEnabled,
    required this.appVersion,
    required this.lastUpdated,
  });

  factory AppSettings.defaultSettings() {
    return AppSettings(
      language: 'en',
      notificationsEnabled: true,
      pushNotificationsEnabled: true,
      emailNotificationsEnabled: true,
      orderNotifications: true,
      paymentNotifications: true,
      promotionalNotifications: false,
      theme: 'system',
      autoLoginEnabled: true,
      appVersion: '1.0.0',
      lastUpdated: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'language': language,
    'notificationsEnabled': notificationsEnabled,
    'pushNotificationsEnabled': pushNotificationsEnabled,
    'emailNotificationsEnabled': emailNotificationsEnabled,
    'orderNotifications': orderNotifications,
    'paymentNotifications': paymentNotifications,
    'promotionalNotifications': promotionalNotifications,
    'theme': theme,
    'autoLoginEnabled': autoLoginEnabled,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      language: json['language'] ?? 'en',
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      pushNotificationsEnabled: json['pushNotificationsEnabled'] ?? true,
      emailNotificationsEnabled: json['emailNotificationsEnabled'] ?? true,
      orderNotifications: json['orderNotifications'] ?? true,
      paymentNotifications: json['paymentNotifications'] ?? true,
      promotionalNotifications: json['promotionalNotifications'] ?? false,
      theme: json['theme'] ?? 'system',
      autoLoginEnabled: json['autoLoginEnabled'] ?? true,
      appVersion: json['appVersion'] ?? '1.0.0',
      lastUpdated: DateTime.now(),
    );
  }
}

class SupportInfo {
  final String phone;
  final String email;
  final String whatsapp;
  final String website;
  final List<FAQItem> faqs;

  SupportInfo({
    required this.phone,
    required this.email,
    required this.whatsapp,
    required this.website,
    required this.faqs,
  });

  factory SupportInfo.fromJson(Map<String, dynamic> json) {
    return SupportInfo(
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      whatsapp: json['whatsapp'] ?? '',
      website: json['website'] ?? '',
      faqs: json['faqs'] != null
          ? (json['faqs'] as List)
              .map((faq) => FAQItem.fromJson(faq))
              .toList()
          : [],
    );
  }
}

class FAQItem {
  final String id;
  final String question;
  final String answer;
  final String category;

  FAQItem({
    required this.id,
    required this.question,
    required this.answer,
    required this.category,
  });

  factory FAQItem.fromJson(Map<String, dynamic> json) {
    return FAQItem(
      id: json['id'] ?? '',
      question: json['question'] ?? '',
      answer: json['answer'] ?? '',
      category: json['category'] ?? '',
    );
  }
}

class AppInfo {
  final String version;
  final String buildNumber;
  final String releaseNotes;
  final DateTime releaseDate;
  final bool updateAvailable;
  final String? downloadUrl;

  AppInfo({
    required this.version,
    required this.buildNumber,
    required this.releaseNotes,
    required this.releaseDate,
    required this.updateAvailable,
    this.downloadUrl,
  });

  factory AppInfo.fromJson(Map<String, dynamic> json) {
    return AppInfo(
      version: json['version'] ?? '1.0.0',
      buildNumber: json['buildNumber'] ?? '1',
      releaseNotes: json['releaseNotes'] ?? '',
      releaseDate: json['releaseDate'] != null
          ? DateTime.parse(json['releaseDate'])
          : DateTime.now(),
      updateAvailable: json['updateAvailable'] ?? false,
      downloadUrl: json['downloadUrl'],
    );
  }
}
