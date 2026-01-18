import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'main.dart';

import 'models.dart';
import 'widgets.dart';

class OperationsPage extends StatefulWidget {
  final Account account;
  const OperationsPage({super.key, required this.account});

  @override
  State<OperationsPage> createState() => _OperationsPageState();
}

class _OperationsPageState extends State<OperationsPage> {
  @override
  Widget build(BuildContext context) {
    final acc = widget.account;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimary,
        title: Text(acc.name),
      ),

      /// ================= BODY =================
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            /// ===== TABLE HEADER =====
            Container(
              color: Colors.grey.shade200,
              padding: const EdgeInsets.all(8),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text("التاريخ"),
                  Text("التفاصيل"),
                  Text("المبلغ"),
                  Text("الرصيد"),
                ],
              ),
            ),

            /// ===== OPERATIONS LIST =====
            Expanded(
              child: ListView.builder(
                itemCount: acc.operations.length,
                itemBuilder: (c, i) {
                  final op = acc.operations[i];

                  // الرصيد التراكمي حتى هذا الصف
                  double currentBalance = acc.operations
                      .sublist(0, i + 1)
                      .fold(
                    0.0,
                        (s, o) =>
                    s + (o.isCredit ? o.amount : -o.amount),
                  );

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(op.date),
                      Text(op.details),
                      Container(
                        padding: const EdgeInsets.all(4),
                        color:
                        op.isCredit ? Colors.green : Colors.red,
                        child: Text(
                          op.amount.toStringAsFixed(0),
                          style:
                          const TextStyle(color: Colors.white),
                        ),
                      ),
                      Text(currentBalance.toStringAsFixed(0)),
                    ],
                  );
                },
              ),
            ),

            /// ===== BOTTOM SUMMARY =====
            Container(
              color: Colors.grey.shade300,
              padding: const EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("له: ${acc.credit.toStringAsFixed(0)}"),
                  Text("عليه: ${acc.debit.toStringAsFixed(0)}"),
                  Text(
                    "الرصيد: ${acc.balance.toStringAsFixed(0)}",
                    style:
                    const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      /// ===== ADD OPERATION BUTTON =====
      floatingActionButton: FloatingActionButton(
        backgroundColor: kPrimary,
        child: const Icon(Icons.add),
        onPressed: showAddOperationDialog,
      ),
    );
  }

  /// ================= ADD OPERATION =================
  void showAddOperationDialog() {
    final amountController = TextEditingController();
    final details = TextEditingController();
    double sliderValue = 0;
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
                      header("إضافة عملية"),

                      inputField(
                        Icons.person,
                        widget.account.name,
                        TextEditingController(
                            text: widget.account.name),
                      ),

                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.calculate),
                          hintText: "المبلغ",
                        ),
                        onChanged: (v) {
                          final val = double.tryParse(v);
                          if (val != null) {
                            setD(() => sliderValue = val);
                          }
                        },
                      ),

                      Text(
                        "المبلغ: ${sliderValue.toInt()}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold),
                      ),

                      Slider(
                        min: 0,
                        max: 100000,
                        divisions: 1000,
                        value: sliderValue,
                        onChanged: (v) {
                          setD(() {
                            sliderValue = v;
                            amountController.text =
                                v.toInt().toString();
                          });
                        },
                      ),

                      inputField(Icons.edit, "التفاصيل", details),

                      InkWell(
                        onTap: () async {
                          final img = await ImagePicker()
                              .pickImage(
                              source: ImageSource.gallery);
                          if (img != null) {
                            setD(() => image = File(img.path));
                          }
                        },
                        child: const Row(
                          children: [
                            Icon(Icons.camera_alt,
                                color: kPrimary),
                            SizedBox(width: 8),
                            Text("إضافة صورة"),
                          ],
                        ),
                      ),

                      if (image != null)
                        Image.file(image!, height: 120),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Radio(
                            value: true,
                            groupValue: isCredit,
                            onChanged: (_) =>
                                setD(() => isCredit = true),
                          ),
                          const Text("له"),
                          Radio(
                            value: false,
                            groupValue: isCredit,
                            onChanged: (_) =>
                                setD(() => isCredit = false),
                          ),
                          const Text("عليه"),
                        ],
                      ),

                      saveButton(() {
                        widget.account.operations.add(
                          Operation(
                            amount: sliderValue,
                            details: details.text,
                            date: DateTime.now()
                                .toString()
                                .substring(0, 16),
                            isCredit: isCredit,
                            image: image,
                          ),
                        );
                        Get.back();
                        setState(() {});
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
