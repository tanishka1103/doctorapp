import 'package:flutter/material.dart';

class EditProfilePage extends StatefulWidget {
  final String timeSlot;
  final List<String> workingDays;
  final List<Map<String, String>> services;

  const EditProfilePage({
    super.key,
    required this.timeSlot,
    required this.workingDays,
    required this.services,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late List<String> selectedDays;
  late List<String> selectedServices;

  TimeOfDay? startTime;
  TimeOfDay? endTime;

  final days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

  /// ✅ FAIR SERVICE CHARGES
  final Map<String, String> servicePriceMap = {
    "General Checkup": "300",
    "Home Visit": "500",
    "BP Check": "150",
    "Diabetes Check": "200",
    "ECG": "800",
  };

  @override
  void initState() {
    super.initState();
    selectedDays = List.from(widget.workingDays);

    selectedServices = widget.services.map((s) => s["name"]!).toList();

    if (selectedServices.isEmpty) {
      selectedServices.add(servicePriceMap.keys.first);
    }
  }

  Future<void> pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        isStart ? startTime = picked : endTime = picked;
      });
    }
  }

  String get formattedTimeSlot {
    if (startTime == null || endTime == null) return "Select Time Slot";
    return "${startTime!.format(context)} - ${endTime!.format(context)}";
  }

  InputDecoration fieldStyle(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: const Color(0xffF1F5F9),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFFF7FA),
      body: Column(
        children: [
          /// 🔵 HEADER
          Container(
            height: 110,
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xff2196F3),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 48, left: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "Edit Profile",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// ⏰ TIME SLOT
                  const Text(
                    "Time Slot",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => pickTime(true),
                          child: InputDecorator(
                            decoration: fieldStyle("Start Time"),
                            child: Text(
                              startTime?.format(context) ?? "Start Time",
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => pickTime(false),
                          child: InputDecorator(
                            decoration: fieldStyle("End Time"),
                            child: Text(endTime?.format(context) ?? "End Time"),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  /// 📅 WORKING DAYS
                  const Text(
                    "Working Days",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 8,
                    children: days.map((d) {
                      final selected = selectedDays.contains(d);
                      return ChoiceChip(
                        label: Text(d),
                        selected: selected,
                        selectedColor: Colors.blue.shade100,
                        onSelected: (v) {
                          setState(() {
                            v ? selectedDays.add(d) : selectedDays.remove(d);
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 25),

                  /// 🛠 SERVICES
                  const Text(
                    "Services",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  ...selectedServices.asMap().entries.map((entry) {
                    final index = entry.key;
                    final service = entry.value;

                    /// ✅ Available services for THIS dropdown
                    final availableServices = servicePriceMap.keys
                        .where(
                          (s) =>
                              s == service || // keep current selection
                              !selectedServices.contains(s),
                        )
                        .toList();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: service,
                              items: availableServices.map((s) {
                                return DropdownMenuItem(
                                  value: s,
                                  child: Text(s),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedServices[index] = value!;
                                });
                              },
                              decoration: fieldStyle("Select Service"),
                            ),
                          ),

                          const SizedBox(width: 10),

                          Container(
                            width: 80,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xffF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "₹${servicePriceMap[service]}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: selectedServices.length == 1
                                ? null
                                : () {
                                    setState(() {
                                      selectedServices.removeAt(index);
                                    });
                                  },
                          ),
                        ],
                      ),
                    );
                  }),

                  /// ➕ ADD SERVICE (only if available)
                  if (selectedServices.length < servicePriceMap.length)
                    TextButton.icon(
                      onPressed: () {
                        final remaining = servicePriceMap.keys
                            .where((s) => !selectedServices.contains(s))
                            .toList();

                        if (remaining.isNotEmpty) {
                          setState(() {
                            selectedServices.add(remaining.first);
                          });
                        }
                      },
                      icon: const Icon(Icons.add, color: Colors.blue),
                      label: const Text(
                        "Add Service",
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),

                  const SizedBox(height: 35),

                  /// 💾 SAVE
                  Center(
                    child: SizedBox(
                      width: 160,
                      height: 45,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context, {
                            "timeSlot": formattedTimeSlot,
                            "workingDays": selectedDays,
                            "services": selectedServices
                                .map(
                                  (s) => {
                                    "name": s,
                                    "charge": servicePriceMap[s]!,
                                  },
                                )
                                .toList(),
                          });
                        },
                        child: const Text(
                          "Save",
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
