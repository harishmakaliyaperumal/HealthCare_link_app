class SlotSplitTime {
  final int slotSplitTimeId;
  final String slotStartTime;
  final String slotEndTime;
  final String slotStatus;

  SlotSplitTime({
    required this.slotSplitTimeId,
    required this.slotStartTime,
    required this.slotEndTime,
    required this.slotStatus,
  });

  factory SlotSplitTime.fromJson(Map<String, dynamic> json) {
    return SlotSplitTime(
      slotSplitTimeId: json['slotSplitTimeId'] ?? 0,
      slotStartTime: json['slotStartTime'] ?? '',
      slotEndTime: json['slotEndTime'] ?? '',
      slotStatus: json['slotStatus'] ?? '',
    );
  }

  bool get isAvailable => slotStatus == 'Available';

  String getTimeRange() {
    return "$slotStartTime - $slotEndTime";
  }
}

class SlotTime {
  final int slotTimeId;
  final String startTime;
  final String endTime;
  final bool isActive;
  final List<SlotSplitTime> slotSplitTimes;

  SlotTime({
    required this.slotTimeId,
    required this.startTime,
    required this.endTime,
    required this.isActive,
    required this.slotSplitTimes,
  });

  factory SlotTime.fromJson(Map<String, dynamic> json) {
    List<SlotSplitTime> splitTimes = [];
    if (json['slotSplitTimes'] != null) {
      splitTimes = (json['slotSplitTimes'] as List)
          .map((slot) => SlotSplitTime.fromJson(slot))
          .toList();
    }

    return SlotTime(
      slotTimeId: json['slotTimeId'] ?? 0,
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      isActive: json['isActive'] ?? false,
      slotSplitTimes: splitTimes,
    );
  }
}

class DaySlot {
  final int daySlotId;
  final String day;
  final String startSlotDate;
  final String endSlotDate;
  final bool isActive;
  final List<SlotTime> slotTimes;

  DaySlot({
    required this.daySlotId,
    required this.day,
    required this.startSlotDate,
    required this.endSlotDate,
    required this.isActive,
    required this.slotTimes,
  });

  factory DaySlot.fromJson(Map<String, dynamic> json) {
    List<SlotTime> times = [];
    if (json['slotTimes'] != null) {
      times = (json['slotTimes'] as List)
          .map((time) => SlotTime.fromJson(time))
          .toList();
    }

    return DaySlot(
      daySlotId: json['daySlotId'] ?? 0,
      day: json['day'] ?? '',
      startSlotDate: json['startSlotDate'] ?? '',
      endSlotDate: json['endSlotDate'] ?? '',
      isActive: json['isActive'] ?? false,
      slotTimes: times,
    );
  }
}

class DoctorSlot {
  final int doctorSlotId;
  final List<DaySlot> daySlots;

  DoctorSlot({
    required this.doctorSlotId,
    required this.daySlots,
  });

  factory DoctorSlot.fromJson(Map<String, dynamic> json) {
    List<DaySlot> days = [];
    if (json['daySlots'] != null) {
      days = (json['daySlots'] as List)
          .map((day) => DaySlot.fromJson(day))
          .toList();
    }

    return DoctorSlot(
      doctorSlotId: json['doctorSlotId'] ?? 0,
      daySlots: days,
    );
  }
}

class DoctorSlotsResponse {
  final int userId;
  final String userName;
  final List<DoctorSlot> doctorSlots;

  DoctorSlotsResponse({
    required this.userId,
    required this.userName,
    required this.doctorSlots,
  });

  factory DoctorSlotsResponse.fromJson(Map<String, dynamic> json) {
    List<DoctorSlot> slots = [];
    if (json['doctorSlots'] != null) {
      slots = (json['doctorSlots'] as List)
          .map((slot) => DoctorSlot.fromJson(slot))
          .toList();
    }

    return DoctorSlotsResponse(
      userId: json['userId'] ?? 0,
      userName: json['userName'] ?? '',
      doctorSlots: slots,
    );
  }
}