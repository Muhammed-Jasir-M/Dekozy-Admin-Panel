import 'package:intl/intl.dart';

class AFormatter {
  static String formatDate(DateTime? date) {
    date ??= DateTime.now();
    final onlyDate = DateFormat('dd-MMM-yyyy').format(date);
    final onlyTime = DateFormat('hh:mm a').format(date);
    return '$onlyDate at $onlyTime';
  }

  static String formatCurrency(double amount) {
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    ).format(amount);
  }

  static String formatPhoneNumber(String phoneNumber) {
    // Format 10-digit Indian phone numbers as: 12345 67890
    if (phoneNumber.length == 10) {
      return '${phoneNumber.substring(0, 5)} ${phoneNumber.substring(5)}';
    }

    return phoneNumber;
  }

  static String internationalFormatPhoneNumber(String phoneNumber) {
    // Remove any non-digit characters from the phone number
    var digitsOnly = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.isEmpty) return '';

    // Determine country code, defaulting to India (+91) if 10 digits or starts with 91
    String countryCode;
    if (digitsOnly.length == 10) {
      countryCode = '+91';
    } else if (digitsOnly.startsWith('91') && digitsOnly.length >= 12) {
      countryCode = '+91';
      digitsOnly = digitsOnly.substring(2);
    } else if (digitsOnly.length >= 2) {
      countryCode = '+${digitsOnly.substring(0, 2)}';
      digitsOnly = digitsOnly.substring(2);
    } else {
      return '+$digitsOnly';
    }

    // Format as an Indian number if it’s a 10-digit number
    if (countryCode == '+91' && digitsOnly.length == 10) {
      return '$countryCode ${digitsOnly.substring(0, 5)} ${digitsOnly.substring(5)}';
    }

    // General fallback for other international formats, grouping by 2 digits
    final formattedNumber = StringBuffer();
    formattedNumber.write(countryCode);
    if (digitsOnly.isNotEmpty) {
      formattedNumber.write(' ');
    }
    int i = 0;

    while (i < digitsOnly.length) {
      int groupLength = (i == 0 && countryCode == '+1') ? 3 : 2;
      int end = (i + groupLength).clamp(0, digitsOnly.length);
      formattedNumber.write(digitsOnly.substring(i, end));
      if (end < digitsOnly.length) {
        formattedNumber.write('-');
      }
      i = end;
    }

    return formattedNumber.toString();
  }
}
