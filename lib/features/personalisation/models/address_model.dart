import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../utils/formatters/formatter.dart';

class AddressModel {
  String id;
  final String name;
  final String phoneNumber;
  final String street;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final DateTime? dateTime;
  bool selectedAddress;

  AddressModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.dateTime,
    this.selectedAddress = true,
  });

  String get formattedPhoneNo => AFormatter.formatPhoneNumber(phoneNumber);

  static AddressModel empty() => AddressModel(
        id: '',
        name: '',
        phoneNumber: '',
        street: '',
        city: '',
        state: '',
        postalCode: '',
        country: '',
      );

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'Name': name,
      'PhoneNumber': phoneNumber,
      'Street': street,
      'City': city,
      'State': state,
      'PostalCode': postalCode,
      'Country': country,
      'DateTime': DateTime.now(),
      'SelectedAddress': selectedAddress,
    };
  }

  factory AddressModel.fromMap(Map<String, dynamic> data) {
    final rawDate = data['DateTime'];
    return AddressModel(
      id: (data['Id'] ?? '').toString(),
      name: (data['Name'] ?? '').toString(),
      phoneNumber: (data['PhoneNumber'] ?? '').toString(),
      street: (data['Street'] ?? '').toString(),
      city: (data['City'] ?? '').toString(),
      state: (data['State'] ?? '').toString(),
      postalCode: (data['PostalCode'] ?? '').toString(),
      country: (data['Country'] ?? '').toString(),
      selectedAddress: data['SelectedAddress'] as bool? ?? false,
      dateTime: rawDate is Timestamp
          ? rawDate.toDate()
          : (rawDate is DateTime ? rawDate : null),
    );
  }

  factory AddressModel.fromDocumentSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>?;

    if (data == null) {
      return AddressModel.empty();
    }

    final rawDate = data['DateTime'];
    return AddressModel(
      id: snapshot.id,
      name: (data['Name'] ?? '').toString(),
      phoneNumber: (data['PhoneNumber'] ?? '').toString(),
      street: (data['Street'] ?? '').toString(),
      city: (data['City'] ?? '').toString(),
      state: (data['State'] ?? '').toString(),
      postalCode: (data['PostalCode'] ?? '').toString(),
      country: (data['Country'] ?? '').toString(),
      selectedAddress: data['SelectedAddress'] as bool? ?? false,
      dateTime: rawDate is Timestamp
          ? rawDate.toDate()
          : (rawDate is DateTime ? rawDate : null),
    );
  }

  @override
  String toString() {
    if ((street.isEmpty) &&
        (city.isEmpty) &&
        (state.isEmpty) &&
        (postalCode.isEmpty) &&
        (country.isEmpty)) {
      return '';
    }

    return '$street, $city, $state, $postalCode, $country';
  }
}
