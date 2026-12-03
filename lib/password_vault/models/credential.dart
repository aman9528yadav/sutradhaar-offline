import 'package:flutter/foundation.dart';

enum StrengthTier { strong, fair, weak }

@immutable
class PasswordHistoryEntry {
  final String password;
  final String changedAt;

  const PasswordHistoryEntry({
    required this.password,
    required this.changedAt,
  });

  Map<String, dynamic> toJson() => {
        'password': password,
        'changedAt': changedAt,
      };

  factory PasswordHistoryEntry.fromJson(Map<String, dynamic> json) =>
      PasswordHistoryEntry(
        password: json['password'] as String? ?? '',
        changedAt: json['changedAt'] as String? ?? '',
      );
}

@immutable
class PasswordStrengthResult {
  final int score;
  final String label;
  final StrengthTier tier;
  final int bars;
  final bool isShortOrPin;

  const PasswordStrengthResult({
    required this.score,
    required this.label,
    required this.tier,
    required this.bars,
    required this.isShortOrPin,
  });
}

@immutable
class Credential {
  final String id;
  final String title;
  final String username;
  final String password;
  final String totpSecret;
  final String website;
  final String category;
  final bool isFavorite;
  final String notes;
  final List<PasswordHistoryEntry> passwordHistory;
  final String updatedAt;

  const Credential({
    required this.id,
    required this.title,
    required this.username,
    required this.password,
    this.totpSecret = '',
    this.website = '',
    this.category = 'Apps',
    this.isFavorite = false,
    this.notes = '',
    this.passwordHistory = const [],
    this.updatedAt = 'Just now',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'username': username,
        'password': password,
        'totpSecret': totpSecret,
        'website': website,
        'category': category,
        'isFavorite': isFavorite,
        'notes': notes,
        'passwordHistory': passwordHistory.map((e) => e.toJson()).toList(),
        'updatedAt': updatedAt,
      };

  factory Credential.fromJson(Map<String, dynamic> json) => Credential(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        username: json['username'] as String? ?? '',
        password: json['password'] as String? ?? '',
        totpSecret: json['totpSecret'] as String? ?? '',
        website: json['website'] as String? ?? '',
        category: json['category'] as String? ?? 'Apps',
        isFavorite: json['isFavorite'] as bool? ?? false,
        notes: json['notes'] as String? ?? '',
        passwordHistory: (json['passwordHistory'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(PasswordHistoryEntry.fromJson)
            .toList(),
        updatedAt: json['updatedAt'] as String? ?? 'Just now',
      );

  Credential copyWith({
    String? id,
    String? title,
    String? username,
    String? password,
    String? totpSecret,
    String? website,
    String? category,
    bool? isFavorite,
    String? notes,
    List<PasswordHistoryEntry>? passwordHistory,
    String? updatedAt,
  }) {
    return Credential(
      id: id ?? this.id,
      title: title ?? this.title,
      username: username ?? this.username,
      password: password ?? this.password,
      totpSecret: totpSecret ?? this.totpSecret,
      website: website ?? this.website,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
      notes: notes ?? this.notes,
      passwordHistory: passwordHistory ?? this.passwordHistory,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

@immutable
class VaultHealthSummary {
  final int total;
  final int strongCount;
  final int weakCount;
  final int shortOrPinCount;
  final int reusedCount;
  final int healthScore;
  final String statusLabel;

  const VaultHealthSummary({
    required this.total,
    required this.strongCount,
    required this.weakCount,
    required this.shortOrPinCount,
    required this.reusedCount,
    required this.healthScore,
    required this.statusLabel,
  });
}

enum GeneratorMode { chars, passphrase, pin }

enum AuditFilterType { weak, shortOrPin, reused }

@immutable
class ToastMessage {
  final String id;
  final String message;
  final String subtext;

  const ToastMessage({
    required this.id,
    required this.message,
    this.subtext = '',
  });
}

const List<String> kVaultCategories = [
  'All',
  'Favorites',
  'Social',
  'Finance',
  'Work',
  'Apps',
];

const List<String> kFormCategories = [
  'Social',
  'Finance',
  'Work',
  'Apps',
];

const List<Credential> kInitialCredentials = [
  Credential(
    id: 'cred-1',
    title: 'CloudDrive Pro',
    username: 'alex.morgan@clouddrive.io',
    password: 'C9#mP2\$vL8!qR5@xW',
    totpSecret: 'JBSWY3DPEHPK3PXP',
    website: 'https://clouddrive.pro',
    category: 'Work',
    isFavorite: true,
    notes: 'Primary design & client asset storage bucket.',
    passwordHistory: [
      PasswordHistoryEntry(password: 'OldCloud#9912!aB', changedAt: '14d ago'),
    ],
    updatedAt: '2h ago',
  ),
  Credential(
    id: 'cred-2',
    title: 'MetroBank',
    username: 'amorgan_checking',
    password: 'M7&tK4*nZ9^pY3#bQ',
    totpSecret: 'KRSXG5CTMVRXEZLU',
    website: 'https://online.metrobank.example',
    category: 'Finance',
    isFavorite: true,
    notes: 'Checking & high-yield reserve account.',
    passwordHistory: [],
    updatedAt: '1d ago',
  ),
  Credential(
    id: 'cred-3',
    title: 'DevHub',
    username: 'alexmorgan-dev',
    password: 'DevPass123!',
    totpSecret: 'MFRGGZDFMZTWQ2LK',
    website: 'https://devhub.example.org',
    category: 'Apps',
    isFavorite: false,
    notes: 'Personal SSH & CI/CD runner account.',
    passwordHistory: [
      PasswordHistoryEntry(password: 'DevInit2023!', changedAt: '30d ago'),
    ],
    updatedAt: '3d ago',
  ),
  Credential(
    id: 'cred-4',
    title: 'StreamBox',
    username: 'alex.m@streambox.tv',
    password: 'StreamBox2024',
    totpSecret: '',
    website: 'https://streambox.tv',
    category: 'Social',
    isFavorite: false,
    notes: '4K family plan shared with household.',
    passwordHistory: [],
    updatedAt: '5d ago',
  ),
  Credential(
    id: 'cred-5',
    title: 'MailFlow',
    username: 'alex@mailflow.app',
    password: 'DevPass123!',
    totpSecret: 'NBSWY3DPFQQHO33S',
    website: 'https://mailflow.app',
    category: 'Apps',
    isFavorite: false,
    notes: 'Secondary alias & newsletter inbox.',
    passwordHistory: [],
    updatedAt: '1w ago',
  ),
  Credential(
    id: 'cred-6',
    title: 'PaySwift Card PIN',
    username: 'virtual-card-4092',
    password: '4829',
    totpSecret: '',
    website: 'https://payswift.example',
    category: 'Finance',
    isFavorite: false,
    notes: 'Mobile contactless spending PIN.',
    passwordHistory: [],
    updatedAt: '2d ago',
  ),
];
