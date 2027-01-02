import 'package:intl/intl.dart';
import 'package:vellio/components/transaction_dialog.dart';
import 'package:vellio/data/bank_data.dart';
import 'package:vellio/services/file_manager.dart';



class BankServices {
  final BankData bankData = BankData();
  String getNameById(String id) {
    final bankLocation = bankData.bankList.firstWhere((bank) => bank['id'] == id);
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

  Future<double> calculateFees(double amount, String bankId, TransactionType transactionType) async {
    final FileManager settingsManager = FileManager(fileName: "stn-dt", keyName: "stn-key");
    final Map<String, dynamic>? settingsReq = await settingsManager.readFile();
    final Map<String, dynamic> settingsData = settingsReq ?? {};
    final bool calculateFees = settingsData['calculate_fees'] ?? false;
    double fees = 0.0;
    if (amount <= 0) return 0.0;
    if (transactionType == TransactionType.income) return 0.0;
    if (!calculateFees) return 0.0;
    final userBank = bankData.bankList.firstWhere((bank) => bank['id'] == bankId);
    final BankTiers bankTier =  userBank['tier'];
    switch (bankTier) {
      case BankTiers.subsidized:
        if (amount >= 10000) {
          fees += 50.0;
        }
        break;
      case BankTiers.standard:
        if (amount > 5000) {
          fees += 10.0;
        } else if (amount >= 10000) {
          fees += 60.0;
        } else if (amount >= 50000) {
          fees += 100.0;
        }
        break;
        case BankTiers.premium:
        if (amount > 5000) {
          fees += 10.75;
        } else if (amount >= 10000) {
          fees += 64.5;
        } else if (amount >= 50000) {
          fees += 107.5;
        }
        break;
    }
    return fees;
  }
}
