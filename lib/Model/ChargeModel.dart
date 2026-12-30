class GetChargeModel {
  bool? status;
  String? message;
  ChargeData? data;

  GetChargeModel({this.status, this.message, this.data});

  GetChargeModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? ChargeData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class ChargeData {
  dynamic totalHours;
  dynamic dayHours;
  dynamic nightHours;
  dynamic platformCharge;
  dynamic gstAmount;
  dynamic reportingTime;
  dynamic adminCommissionAmount;
  dynamic adminCommission;
  dynamic serviceGstPercent;
  dynamic perHourCharge;
  dynamic nightChargePerHour;
  dynamic baseAmount;
  dynamic nightCharge;
  dynamic dayAmount;
  dynamic totalAmount;
  dynamic type;
  dynamic fromDate;
  dynamic fromTime;
  dynamic toDate;
  dynamic toTime;
  bool? isOutstation;
  String? tripType;
  // The API sends whole and fractional numbers here.
  num? perKmCharge;
  num? distanceKm;
  dynamic? distanceAmount;
  Cars? cars;

  ChargeData(
      {this.totalHours,
      this.dayHours,
      this.nightHours,
      this.platformCharge,
      this.gstAmount,
      this.reportingTime,
      this.adminCommissionAmount,
      this.adminCommission,
      this.serviceGstPercent,
      this.perHourCharge,
      this.nightChargePerHour,
      this.baseAmount,
      this.nightCharge,
      this.dayAmount,
      this.totalAmount,
      this.type,
      this.fromDate,
      this.fromTime,
      this.toDate,
      this.toTime,
      this.isOutstation,
      this.tripType,
      this.perKmCharge,
      this.distanceKm,
      this.distanceAmount,
      this.cars});

  ChargeData.fromJson(Map<String, dynamic> json) {
    totalHours = json['total_hours'];
    dayHours = json['day_hours'];
    nightHours = json['night_hours'];
    platformCharge = json['platform_charge'];
    gstAmount = json['gst_amount'];
    reportingTime = json['reporting_time'];
    adminCommission = json['admin_commission'];
    adminCommissionAmount = json['admin_commission_amount'];
    serviceGstPercent = json['service_gst_percent'];
    perHourCharge = json['per_hour_charge'];
    nightChargePerHour = json['night_charge_per_hour'];
    baseAmount = json['base_amount'];
    nightCharge = json['night_charge'];
    dayAmount = json['day_amount'];
    totalAmount = json['total_amount'];
    type = json['type'];
    fromDate = json['from_date'];
    fromTime = json['from_time'];
    toDate = json['to_date'];
    toTime = json['to_time'];
    cars = json['cars'] != null ? new Cars.fromJson(json['cars']) : null;
    isOutstation = json['is_outstation'];
    tripType = json['trip_type'];
    perKmCharge = num.tryParse('${json['per_km_charge']}');
    distanceKm = num.tryParse('${json['distance_km']}');
    distanceAmount = json['distance_amount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total_hours'] = this.totalHours;
    data['night_hours'] = this.nightHours;
    data['platform_charge'] = this.platformCharge;
    data['gst_amount'] = this.gstAmount;
    data['admin_commission_amount'] = this.adminCommissionAmount;
    data['admin_commission'] = this.adminCommission;
    data['service_gst_percent'] = this.serviceGstPercent;
    data['per_hour_charge'] = this.perHourCharge;
    data['night_charge_per_hour'] = this.nightChargePerHour;
    data['base_amount'] = this.baseAmount;
    data['night_charge'] = this.nightCharge;
    data['total_amount'] = this.totalAmount;
    data['type'] = this.type;
    data['from_date'] = this.fromDate;
    data['from_time'] = this.fromTime;
    data['to_date'] = this.toDate;
    data['to_time'] = this.toTime;
    if (this.cars != null) {
      data['cars'] = this.cars!.toJson();
    }
    data['is_outstation'] = this.isOutstation;
    data['trip_type'] = this.tripType;
    data['per_km_charge'] = this.perKmCharge;
    data['distance_km'] = this.distanceKm;
    data['distance_amount'] = this.distanceAmount;
    return data;
  }
}

class Cars {
  String? id;
  dynamic carTypeId;
  String? carImage;
  String? carModel;
  String? status;
  String? isMinioutstation;
  String? perHourCharges;
  String? carImagePath;

  Cars(
      {this.id,
      this.carTypeId,
      this.carImage,
      this.carModel,
      this.status,
      this.isMinioutstation,
      this.perHourCharges,
      this.carImagePath});

  Cars.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    carTypeId = json['car_type_id'];
    carImage = json['car_image'];
    carModel = json['car_model'];
    status = json['status'];
    isMinioutstation = json['is_minioutstation'];
    perHourCharges = json['per_hour_charges'];
    carImagePath = json['car_image_path'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['car_type_id'] = this.carTypeId;
    data['car_image'] = this.carImage;
    data['car_model'] = this.carModel;
    data['status'] = this.status;
    data['is_minioutstation'] = this.isMinioutstation;
    data['per_hour_charges'] = this.perHourCharges;
    data['car_image_path'] = this.carImagePath;
    return data;
  }
}
