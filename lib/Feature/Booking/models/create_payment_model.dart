// To parse this JSON data, do
//
//     final cretepaymentmodel = cretepaymentmodelFromJson(jsonString);

import 'dart:convert';

Cretepaymentmodel cretepaymentmodelFromJson(String str) => Cretepaymentmodel.fromJson(json.decode(str));

String cretepaymentmodelToJson(Cretepaymentmodel data) => json.encode(data.toJson());

class Cretepaymentmodel {
    int appointmentId;
    int cashAmount;
    int btAmount;
    int cpAmount;
    String description;

    Cretepaymentmodel({
        required this.appointmentId,
        required this.cashAmount,
        required this.btAmount,
        required this.cpAmount,
        required this.description,
    });

    factory Cretepaymentmodel.fromJson(Map<String, dynamic> json) => Cretepaymentmodel(
        appointmentId: json["appointment_id"],
        cashAmount: json["cash_amount"],
        btAmount: json["bt_amount"],
        cpAmount: json["cp_amount"],
        description: json["description"],
    );

    Map<String, dynamic> toJson() => {
        "appointment_id": appointmentId,
        "cash_amount": cashAmount,
        "bt_amount": btAmount,
        "cp_amount": cpAmount,
        "description": description,
    };
}
