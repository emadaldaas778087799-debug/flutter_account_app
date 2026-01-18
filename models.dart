import 'dart:io';

class Operation {
  double amount;
  String details;
  String date;
  bool isCredit;
  File? image;

  Operation({
    required this.amount,
    required this.details,
    required this.date,
    required this.isCredit,
    this.image,
  });
}

class Account {
  String name;
  File? image;
  List<Operation> operations = [];

  Account(this.name, {this.image});

  double get credit =>
      operations.where((o) => o.isCredit).fold(0.0, (s, o) => s + o.amount);

  double get debit =>
      operations.where((o) => !o.isCredit).fold(0.0, (s, o) => s + o.amount);

  double get balance => credit - debit;
}
