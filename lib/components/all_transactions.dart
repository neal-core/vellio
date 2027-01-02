// import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vellio/components/transaction_card.dart';
import 'package:vellio/components/transaction_dialog.dart';
import 'package:vellio/data/transaction_data.dart';
import 'package:vellio/services/bank_services.dart';
import 'package:vellio/services/color_manager.dart';

class AllTransactions {
  final Map<String, dynamic> data;
  const AllTransactions({required this.data});
}

void allTransactionsSheet(
  BuildContext ctx,
  List<Map<String, dynamic>> transactions,
  bool isDark,
  String amtFormat,
) {
  final BankServices bankServices = BankServices();
  String formatAmount(double amount) =>
      bankServices.formatAmount(amount, amtFormat);
  showModalBottomSheet(
    context: ctx,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => AllTransactionsModal(
      transactions: transactions,
      isDark: isDark,
      formatAmount: formatAmount,
    ),
  );
}

class AllTransactionsModal extends StatefulWidget {
  final List<Map<String, dynamic>> transactions;
  final bool isDark;
  final String Function(double amount) formatAmount;
  const AllTransactionsModal({
    super.key,
    required this.transactions,
    required this.isDark,
    required this.formatAmount,
  });
  @override
  State<AllTransactionsModal> createState() => _AllTransactionsState();
}

class _AllTransactionsState extends State<AllTransactionsModal> {
  final TextEditingController _searchController = TextEditingController();
  late String _query = '';
  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final next = _searchController.text.trim().toLowerCase();
      if (next != _query) {
        setState(() => _query = next);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredList {
    if (_query.isEmpty) return widget.transactions;
    return widget.transactions.where((trx) {
      final dynamic category = trx['category'];
      final String categoryName = trx['isDebit']
          ? expNameLocate(category)
          : incNameLocate(category);
      return trx['title'].toLowerCase().contains(_query) ||
          categoryName.toLowerCase().contains(_query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final ColorManager colorManager = ColorManager(context: context);
    final surface = colorManager.themeColSet(0xFFF8F9FA, 0xFF0F172A);
    final accent = Color(0xFF7D70C9);
    final items = _filteredList;

    return DraggableScrollableSheet(
      minChildSize: 0.5,
      initialChildSize: 0.9,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        "All Transactions",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      "${items.length}",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(fontSize: 15),
                  decoration: InputDecoration(
                    hintText: "Search...",
                    hintStyle: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontSize: 14),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () => _searchController.clear(),
                            icon: Icon(
                              Icons.clear,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.color,
                              size: 20,
                            ),
                          ),
                    filled: true,
                    fillColor: Theme.of(context).cardTheme.color,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: colorManager.themeColSet(0x0F000000, 0x0FFFFFFF),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.0),
                      borderSide: BorderSide(color: accent, width: 1.5),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsetsGeometry.symmetric(
                            horizontal: 32,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 42,
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.color,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _query.isEmpty
                                    ? "No transactions recorded yet"
                                    : "No matches for $_query",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).textTheme.labelMedium?.color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final trx = items[index];
                          final String title = trx['title'];
                          final dynamic rawCat = trx['category'];
                          final bool isDebit = trx['isDebit'];
                          final String category = isDebit
                              ? expNameLocate(rawCat)
                              : incNameLocate(rawCat);
                          final String strAmt =
                              "${isDebit ? "-" : "+"}₦${widget.formatAmount((trx['amount'] as num?)?.toDouble() ?? 0.00)}";
                          final TransactionType transactionType = isDebit
                              ? TransactionType.expense
                              : TransactionType.income;
                          final String time = trx['time'];
                          return TransactionCard(
                            title: title,
                            amount: strAmt,
                            category: category,
                            time: time,
                            transactionType: transactionType,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
