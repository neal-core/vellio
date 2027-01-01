import 'package:intl/intl.dart';

class BankServices {
  static const _bankLogoPath = "assets/logos/banks";
  List<Map<String, dynamic>> bankList = [
    {
      'id': 'access',
      'name': 'Access Bank Plc',
      'icon': '$_bankLogoPath/access.png',
    },
    {
      'id': 'alpha_morgan',
      'name': 'Alpha Morgan Bank',
      'icon': '$_bankLogoPath/alpha_morgan.png',
    },
    {'id': 'citi', 'name': 'Citibank Ltd', 'icon': '$_bankLogoPath/citi.png'},
    {'id': 'eco', 'name': 'Ecobank Plc', 'icon': '$_bankLogoPath/eco.png'},
    {
      'id': 'fidelity',
      'name': 'Fidelity Bank Plc',
      'icon': '$_bankLogoPath/fidelity.png',
    },
    {
      'id': 'first',
      'name': 'First Bank Nigeria Ltd',
      'icon': '$_bankLogoPath/first_bank.png',
    },
    {
      'id': 'fcmb',
      'name': 'First City Monument Bank',
      'icon': '$_bankLogoPath/fcmb.png',
    },
    {
      'id': 'globus',
      'name': 'Globus Bank Ltd',
      'icon': '$_bankLogoPath/globus.png',
    },
  ];
  String getNameById(String id) {
    final bankLocation = bankList.firstWhere((bank) => bank['id'] == id);
    return bankLocation['name'];
  }

  String formatAmount(double amount, String format) {
    switch (format) {
      case "standard":
        return NumberFormat("#,##0.00").format(amount);
      case "compact":
        return NumberFormat.compact().format(amount).toLowerCase();
      case "international":
        return NumberFormat("#,##0").format(amount);
      default:
        return NumberFormat("#,##0.00").format(amount);
    }
  }

  double calculateFees(double amount, String bankId) {
    double fees = 0.0;
    switch (bankId) {
      case 'access':
        if (amount > 3000) {
          fees += 10.0;
        } else if (amount > 15000) {
          fees += 75.0;
        } else if (amount > 120000) {
          fees += 100.0;
        }
        break;
        case 'alpha_morgan':
          if (amount > 500) {
            fees += 10.75;
          } else if (amount > 5000) {
            fees += 26.88;
          } else if (amount > 50000) {
            fees += 53.75;
          }
          break;
    }
    return fees;
  }
}
