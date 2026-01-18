import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'main.dart';

import 'models.dart';
import 'operations_page.dart';
import 'widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Account> accounts = [];

  @override
  Widget build(BuildContext context) {
    double totalCredit = accounts.fold(0, (s, a) => s + a.credit);
    double totalDebit = accounts.fold(0, (s, a) => s + a.debit);
    double totalBalance = totalCredit - totalDebit;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimary,
        title: Text('accounts'.tr),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              Get.updateLocale(
                Get.locale!.languageCode == 'ar'
                    ? const Locale('en')
                    : const Locale('ar'),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: ListView(
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: kPrimary),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.account_balance_wallet,
                        color: Colors.white, size: 40),
                    const SizedBox(height: 10),
                    Text('app_title'.tr,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 18)),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: const Text("تغيير اللغة"),
                onTap: () {
                  Get.updateLocale(
                    Get.locale!.languageCode == 'ar'
                        ? const Locale('en')
                        : const Locale('ar'),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.info),
                title: Text('about'.tr),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'app_title'.tr,
                    applicationVersion: '1.0',
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: Text('logout'.tr),
                onTap: () => Get.offAll(const LoginPage()),
              ),
            ],
          ),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: accounts.isEmpty
            ? Center(child: Text('no_accounts'.tr))
            : ListView.builder(
          itemCount: accounts.length,
          itemBuilder: (c, i) {
            final acc = accounts[i];
            return Card(
              child: ListTile(
                title: Text(acc.name),
                subtitle: Text(
                    "${'balance'.tr}: ${acc.balance.toStringAsFixed(0)}"),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Get.to(() => OperationsPage(account: acc))!
                      .then((_) => setState(() {}));
                },
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.grey.shade300,
        padding: const EdgeInsets.all(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("${'credit'.tr}: ${totalCredit.toStringAsFixed(0)}"),
            Text("${'debit'.tr}: ${totalDebit.toStringAsFixed(0)}"),
            Text(
              "${'balance'.tr}: ${totalBalance.toStringAsFixed(0)}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kPrimary,
        child: const Icon(Icons.add),
        onPressed: showAddAccountDialog,
      ),
    );
  }

  void showAddAccountDialog() {
    final name = TextEditingController();
    final amount = TextEditingController();
    bool isCredit = true;
    File? image;

    Get.dialog(
      Dialog(
        child: StatefulBuilder(
          builder: (context, setD) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      header('add_account'.tr),
                      inputField(Icons.person, 'account_name'.tr, name),
                      inputField(Icons.calculate, 'amount'.tr, amount),
                      InkWell(
                        onTap: () async {
                          final img = await ImagePicker()
                              .pickImage(source: ImageSource.gallery);
                          if (img != null) {
                            setD(() => image = File(img.path));
                          }
                        },
                        child: Row(
                          children: [
                            const Icon(Icons.camera_alt, color: kPrimary),
                            const SizedBox(width: 8),
                            Text('add_image'.tr),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Radio(
                              value: true,
                              groupValue: isCredit,
                              onChanged: (_) =>
                                  setD(() => isCredit = true)),
                          Text('credit'.tr),
                          Radio(
                              value: false,
                              groupValue: isCredit,
                              onChanged: (_) =>
                                  setD(() => isCredit = false)),
                          Text('debit'.tr),
                        ],
                      ),
                      saveButton(() {
                        final acc = Account(name.text, image: image);
                        if (amount.text.isNotEmpty) {
                          acc.operations.add(
                            Operation(
                              amount: double.parse(amount.text),
                              details: 'افتتاح الحساب',
                              date: DateTime.now()
                                  .toString()
                                  .substring(0, 16),
                              isCredit: isCredit,
                            ),
                          );
                        }
                        setState(() => accounts.add(acc));
                        Get.back();
                      }),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
