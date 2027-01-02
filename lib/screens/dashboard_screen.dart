import 'dart:isolate';

import 'package:flutter/services.dart';
// import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:vellio/components/all_transactions.dart';
import 'package:vellio/components/quick_action_button.dart';
import 'package:vellio/components/transaction_card.dart';
import 'package:vellio/components/transaction_dialog.dart';
import 'package:vellio/data/transaction_data.dart';
import 'package:vellio/screens/settings_screen.dart';
import 'package:vellio/services/background_updates.dart';
import 'package:vellio/services/bank_services.dart';
import 'package:vellio/services/file_manager.dart';
import 'package:vellio/services/onboarding_data_manager.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  Isolate? worker;
  final receivePort = ReceivePort();
  late Future<Map<String, dynamic>> obData;
  late String username = "...";
  late String amount = "0.0";
  late String balance = "0.0";
  late String formattedAmount = "";
  List<Map<String, dynamic>> transactions = [];
  List<String> cats = [];
  late String amtFormat = "standard";

  void fetchUserData() async {
    final OnboardingDataManager dataManager = OnboardingDataManager();
    Map<String, dynamic> userdata = await dataManager.readFile() ?? {};
    final String tempHolder = userdata['name'] as String;
    setState(() => username = tempHolder.split(" ")[0]);
  }

  @override
  void initState() {
    super.initState();
    obData = fetchObData();
    fetchUserData();
    fetchTrData();
    startWorker();
  }

  @override
  void dispose() {
    worker?.kill(priority: Isolate.immediate);
    receivePort.close();
    super.dispose();
  }

  Future<void> startWorker() async {
    final BackgroundUpdates backgroundUpdates = BackgroundUpdates();
    final BankServices bankServices = BankServices();
    RootIsolateToken rootToken = RootIsolateToken.instance!;
    worker = await Isolate.spawn(backgroundUpdates.settingsData, [
      receivePort.sendPort,
      rootToken,
    ]);
    receivePort.listen((data) {
      final List<String> dataSplit = data.split("--");
      final format = dataSplit[0];
      setState(() => amtFormat = format);
      final value = double.parse(dataSplit[1]);
      if (!mounted) return;
      setState(() {
        amount = bankServices.formatAmount(value, format);
        balance = bankServices.formatAmount(value, "standard");
      });
    });
  }

  Future<void> addTransaction(Map<String, dynamic> data) async {
    final FileManager fileManager = FileManager(
      fileName: "trnsc-dt",
      keyName: "trnsc-key",
    );
    final FileManager settingsManager = FileManager(fileName: "stn-dt", keyName: "stn-key");
    final OnboardingDataManager dataManager = OnboardingDataManager();
    final BankServices bankServices = BankServices();
    final Map<String, dynamic> transactionData = data;
    final categoryName = transactionData['isDebit']
        ? expNameLocate(transactionData['category'])
        : incNameLocate(transactionData['category']);
    transactionData['category'] = categoryName;

    await fileManager.addTransaction(transactionData);
    final Map<String, dynamic>? userData = await dataManager.readFile();
    final Map<String, dynamic>? settingsReq = await settingsManager.readFile();
    final Map<String, dynamic> settingsData = settingsReq ?? {};
    if (userData != null) {
      final double balance =
          (userData['balance'] as num?)?.toDouble() ??
          (userData['budget'] as num?)?.toDouble() ??
          0.00;
      final double amt = (data['amount'] as num).toDouble();
      final double newBal = data['isDebit'] ? (balance - amt) : (balance + amt);
      final double calculatedFees = await bankServices.calculateFees(amt, settingsData['bank'] ?? 'access', transactionData['isDebit'] ? TransactionType.expense : TransactionType.income);
      final double chargedBal = newBal - calculatedFees;
      await dataManager.writeFile(
        name: userData['name'] as String,
        categories: List<String>.from(userData['categories'] ?? []),
        trackMethod: userData['track_method'] as String,
        budget: (userData['budget'] as num).toDouble(),
        balance: chargedBal,
      );
    }
    final List<Map<String, dynamic>>? dataFetched = await fileManager
        .readFile();
    if (dataFetched != null) {
      for (var item in dataFetched) {
        final categoryId = item['isDebit']
            ? expIdLocate(item['category'])
            : incIdLocate(item['category']);
        item['category'] = categoryId;
      }
    }
    setState(() => transactions = dataFetched ?? myTransactions);
  }

  Future<void> fetchTrData() async {
    final FileManager fileManager = FileManager(
      fileName: "trnsc-dt",
      keyName: "trnsc-key",
    );
    final List<Map<String, dynamic>>? dataFetched = await fileManager
        .readFile();
    if (dataFetched != null) {
      for (var item in dataFetched) {
        final categoryId = item['isDebit']
            ? expIdLocate(item['category'])
            : incIdLocate(item['category']);
        item['category'] = categoryId;
      }
    }
    setState(() => transactions = dataFetched ?? myTransactions);
  }

  Future<Map<String, dynamic>> fetchObData() async {
    final OnboardingDataManager manager = OnboardingDataManager();
    final Map<String, dynamic>? dataFetched = await manager.readFile();
    return dataFetched ?? {};
  }

  final TextEditingController titleController = TextEditingController();
  late String title = "";
  final List<Map<String, dynamic>> myTransactions = [
    {
      'title': "Opay Transfer",
      'amount': 2500,
      'isDebit': true,
      'category': ExpenseCategories.transfer,
      "time": "Today, 10:42 AM",
    },
    {
      "title": "Salary Deposit",
      "amount": 150000,
      "isDebit": false,
      'category': IncomeCategories.wages,
      "time": "Yesterday, 08:00 AM",
    },
    {
      "title": "Airtime Recharge",
      'amount': 1000,
      'isDebit': true,
      'category': ExpenseCategories.mobileData,
      'time': "Sep 12, 02:15 PM",
    },
  ];

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome back",
                          style: Theme.of(
                            context,
                          ).textTheme.titleSmall?.copyWith(fontSize: 14),
                        ),
                        SizedBox(height: 4),
                        Text(
                          username,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFE1E2F4),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: IconButton(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SettingsScreen(),
                            ),
                          );
                        },
                        icon: Icon(
                          Icons.settings_outlined,
                          color: Theme.of(context).textTheme.titleMedium?.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        isDark
                            ? const Color(0xFF27214F)
                            : const Color(0xFF7D70C9),
                        isDark
                            ? const Color(0xFF545EA6)
                            : const Color(0xFF9CA5E6),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0x3D545EA6),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                    border: Border.all(
                      color: const Color(0x4C6E75C3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Total Balance",
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontSize: 16,
                          color: isDark
                              ? Theme.of(context).textTheme.titleSmall?.color
                              : Color(0xFFD9D3FE),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "₦ $amount",
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: 40,
                          color: Color(0xFFFFFFFF),
                          letterSpacing: -1.0,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          QuickActionButton(
                            title: "Add Expense",
                            icon: Icons.remove_circle_outline,
                            color: isDark
                                ? Color(0xFFEF4444)
                                : Color(0xFFA95A6B),
                            subFn: () {
                              transactionModal(
                                context,
                                TransactionType.expense,
                                double.tryParse(amount) ?? 0.00,
                                (saveData) async {
                                  setState(() {
                                    myTransactions.insert(0, saveData);
                                  });
                                  await addTransaction(saveData);
                                },
                              );
                            },
                          ),
                          const SizedBox(width: 12),
                          QuickActionButton(
                            title: "Add Income",
                            icon: Icons.add_circle_outline,
                            color: isDark
                                ? Color(0xFF10B981)
                                : Color(0xFF427467),
                            subFn: () {
                              transactionModal(
                                context,
                                TransactionType.income,
                                double.tryParse(amount) ?? 0.00,
                                (saveData) async {
                                  setState(() {
                                    myTransactions.insert(0, saveData);
                                  });
                                  await addTransaction(saveData);
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 24.0,
                  right: 24.0,
                  top: 32.0,
                  bottom: 16.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Recent Transactions",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        allTransactionsSheet(
                          context,
                          transactions,
                          isDark,
                          amtFormat,
                        );
                      },
                      child: Text(
                        "View All",
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final transaction = transactions[index];
                final bool isDebit = transaction["isDebit"];
                final String title = transaction["title"];
                final String time = transaction["time"];
                final String category = isDebit
                    ? expNameLocate(transaction['category'])
                    : incNameLocate(transaction['category']);
                final String amountStr =
                    "${isDebit ? '-' : '+'}₦${NumberFormat('#,###.##').format(transaction['amount'])}";

                return TransactionCard(
                  title: title,
                  amount: amountStr,
                  category: category,
                  time: time,
                  transactionType: isDebit
                      ? TransactionType.expense
                      : TransactionType.income,
                );
              }, childCount: 3),
            ),
          ],
        ),
      ),
    );
  }
}
