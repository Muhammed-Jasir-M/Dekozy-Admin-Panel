import 'package:aura_kart_admin_panel/features/personalisation/models/address_model.dart';
import 'package:aura_kart_admin_panel/features/shop/models/order_model.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String? id;
  String firstName;
  String lastName;
  String username;
  String email;
  String phoneNumber;
  String profilePicture;
  AppRole role;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<OrderModel>? orders;
  List<AddressModel>? addresses;

  // Constructor
  UserModel({
    this.id,
    this.firstName = '',
    this.lastName = '',
    this.username = '',
    required this.email,
    this.phoneNumber = '',
    this.profilePicture = '',
    this.role = AppRole.user,
    this.createdAt,
    this.updatedAt,
  });

  // Helper Methods
  String get fullName => '$firstName $lastName';

  String get formattedDate => AFormatter.formatDate(createdAt);

  String get formattedUpdatedAtDate => AFormatter.formatDate(updatedAt);

  String get formattedPhoneNo => AFormatter.formatPhoneNumber(phoneNumber);

  // Static function to split full name into first and last name.
  static List<String> nameParts(String fullName) => fullName.split(" ");

  // Static function to generate username from fullname.
  static String generateUsername(String fullName) {
    final nameParts =
        fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (nameParts.isEmpty) return 'dekozy_user';
    final firstName = nameParts[0].toLowerCase();
    final lastName = nameParts.length > 1 ? nameParts[1].toLowerCase() : "";

    final camelCaseUsername = "$firstName$lastName";
    return "dekozy_$camelCaseUsername";
  }

  // Static function to create an empty user model.
  static UserModel empty() => UserModel(
        id: '',
        firstName: '',
        lastName: '',
        phoneNumber: '',
        profilePicture: '',
        username: '',
        email: '',
        role: AppRole.user,
      );

  // Convert model to JSON structure for storing data in Firebase.
  Map<String, dynamic> toJson() {
    return {
      'FirstName': firstName,
      'LastName': lastName,
      'Username': username,
      'Email': email,
      'PhoneNumber': phoneNumber,
      'ProfilePicture': profilePicture,
      'Role': role.name.toString(),
      'CreatedAt': createdAt,
      'UpdatedAt': updatedAt ?? DateTime.now(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  // Factory method to create a UserModel from a Firebase document snapshot.
  factory UserModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();
    if (data != null) {
      return UserModel(
        id: document.id,
        firstName: data['FirstName']?.toString() ?? '',
        lastName: data['LastName']?.toString() ?? '',
        username: data['Username']?.toString() ?? '',
        email: data['Email']?.toString() ?? '',
        phoneNumber: data['PhoneNumber']?.toString() ?? '',
        profilePicture: data['ProfilePicture']?.toString() ?? '',
        role: (data['Role']?.toString().toLowerCase() == AppRole.admin.name)
            ? AppRole.admin
            : AppRole.user,
        createdAt: _parseDate(data['CreatedAt']),
        updatedAt: _parseDate(data['UpdatedAt']),
      );
    } else {
      return UserModel.empty();
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! UserModel) return false;
    return (id ?? '').isNotEmpty && id == other.id;
  }

  @override
  int get hashCode => (id ?? '').isNotEmpty ? id.hashCode : super.hashCode;
}
