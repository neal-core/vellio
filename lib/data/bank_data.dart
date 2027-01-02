enum BankTiers {
  subsidized, standard, premium
}

class BankData {
  static const String _bankLogoPath = "assets/logos/banks";
  List<Map<String, dynamic>> bankList = [
    {
      'id': 'access',
      'name': 'Access Bank Plc',
      'icon': '$_bankLogoPath/access.png',
      'tier': BankTiers.premium
    },
    {
      'id': 'alpha_morgan',
      'name': 'Alpha Morgan Bank',
      'icon': '$_bankLogoPath/alpha_morgan.png',
      'tier': BankTiers.standard
    },
    {'id': 'citi', 'name': 'Citibank Ltd', 'icon': '$_bankLogoPath/citi.png', 'tier': BankTiers.standard},
    {'id': 'eco', 'name': 'Ecobank Plc', 'icon': '$_bankLogoPath/eco.png', 'tier': BankTiers.premium},
    {
      'id': 'fidelity',
      'name': 'Fidelity Bank Plc',
      'icon': '$_bankLogoPath/fidelity.png',
      'tier': BankTiers.premium
    },
    {
      'id': 'first',
      'name': 'First Bank Nigeria Ltd',
      'icon': '$_bankLogoPath/first_bank.png',
      'tier': BankTiers.premium
    },
    {
      'id': 'fcmb',
      'name': 'First City Monument Bank',
      'icon': '$_bankLogoPath/fcmb.png',
      'tier': BankTiers.standard
    },
    {
      'id': 'globus',
      'name': 'Globus Bank Ltd',
      'icon': '$_bankLogoPath/globus.png',
      'tier': BankTiers.standard
    },
  ];
}


