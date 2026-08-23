class IndianCollege {
  final String id;
  final String name;
  final String city;
  final String state;
  final String? district;
  final String category; // IIT, NIT, IIIT, Central Univ, State Univ, Private, etc.
  final String tier;     // Tier 1, Tier 2, Tier 3
  final String? addressLine1;
  final String? addressLine2;
  final String? pinCode;

  const IndianCollege({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    this.district,
    required this.category,
    required this.tier,
    this.addressLine1,
    this.addressLine2,
    this.pinCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'state': state,
      'district': district,
      'category': category,
      'tier': tier,
      'address_line1': addressLine1,
      'address_line2': addressLine2,
      'pin_code': pinCode,
    };
  }

  factory IndianCollege.fromJson(Map<String, dynamic> json) {
    return IndianCollege(
      id: (json['id'] ?? '').toString(),
      name: json['name'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      district: json['district'] as String?,
      category: json['category'] as String? ?? 'General',
      tier: json['tier'] as String? ?? 'Tier 2',
      addressLine1: json['address_line1'] as String?,
      addressLine2: json['address_line2'] as String?,
      pinCode: json['pin_code']?.toString(),
    );
  }
}
