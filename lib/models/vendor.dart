// vendor.dart
import 'dart:convert';

class Vendor {
  final String id;
  final String fullName;
  final String email;
  final String state;
  final String city;
  final String locality;
  final String role;
  final String password;

  Vendor({
    required this.id,
    required this.fullName,
    required this.email,
    required this.state,
    required this.city,
    required this.locality,
    required this.role,
    required this.password,
  });

  /// Convert Vendor to Map
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'email': email,
      'state': state,
      'city': city,
      'locality': locality,
      'role': role,
      'password': password,
    };
  }

  /// Convert Vendor to JSON
  String toJson() => json.encode(toMap());

  /// Create Vendor from Map
  factory Vendor.fromMap(Map<String, dynamic> map) {
    return Vendor(
      id: map['_id'] as String? ?? "",
      fullName: map['fullName'] as String? ?? "",
      email: map['email'] as String? ?? "",
      state: map['state'] as String? ?? "",
      city: map['city'] as String? ?? "",
      locality: map['locality'] as String? ?? "",
      role: map['role'] as String? ?? "",
      password: map['password'] as String? ?? "",
    );
  }

  /// Create Vendor from JSON string
  factory Vendor.fromJson(String source) {
    final Map<String, dynamic> decoded = json.decode(source);

    // Check if it's wrapped inside vendorWithoutPassword (signin response)
    if (decoded.containsKey('vendorWithoutPassword')) {
      final vendorData =
          decoded['vendorWithoutPassword'] as Map<String, dynamic>?;
      if (vendorData == null) {
        throw Exception("Invalid vendor data from API");
      }
      return Vendor.fromMap(vendorData);
    }

    // If it's a plain vendor object (like get-vendor)
    return Vendor.fromMap(decoded);
  }
}
