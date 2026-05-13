import 'package:flutter_riverpod/flutter_riverpod.dart';

class Manager {
  final String name;
  final String role;
  final String phone;
  final String whatsappNumber;
  final String? photoUrl;

  const Manager({
    required this.name,
    required this.role,
    required this.phone,
    required this.whatsappNumber,
    this.photoUrl,
  });
}

const _defaultManager = Manager(
  name: 'Алина Касымова',
  role: 'Ваш персональный менеджер',
  phone: '+77001234567',
  whatsappNumber: '77001234567',
);

final managerProvider = Provider<Manager>((ref) => _defaultManager);
