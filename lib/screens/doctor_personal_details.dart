import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'home_page.dart';

class DoctorPersonalDetails extends StatefulWidget {
  const DoctorPersonalDetails({super.key});

  @override
  State<DoctorPersonalDetails> createState() => _DoctorPersonalDetailsState();
}

class _DoctorPersonalDetailsState extends State<DoctorPersonalDetails> {
  final _formKey = GlobalKey<FormState>();

  /// DEGREES
  final List<String> allDegrees = [
    "MBBS",
    "MD",
    "BDS",
    "BHMS",
    "BAMS",
    "Other",
  ];

  final Map<String, List<Map<String, String>>> degreeServices = {
    "MBBS": [
      {"service": "General Checkup", "charge": "300"},
      {"service": "Fever Treatment", "charge": "400"},
      {"service": "Home Visit", "charge": "600"},
    ],
    "MD": [
      {"service": "Specialist Consultation", "charge": "700"},
      {"service": "Chronic Disease Care", "charge": "900"},
      {"service": "Follow-up Visit", "charge": "500"},
    ],
    "BDS": [
      {"service": "Dental Checkup", "charge": "500"},
      {"service": "Tooth Pain Treatment", "charge": "800"},
      {"service": "Teeth Cleaning", "charge": "700"},
    ],
    "BHMS": [
      {"service": "Homeopathy Consultation", "charge": "400"},
      {"service": "Chronic Disease Care", "charge": "600"},
      {"service": "Allergy Treatment", "charge": "500"},
    ],
    "BAMS": [
      {"service": "Ayurvedic Consultation", "charge": "500"},
      {"service": "Pain Management", "charge": "700"},
      {"service": "Detox Therapy", "charge": "900"},
    ],
  };

  List<String> selectedDegrees = [];
  bool isOtherSelected = false;
  final TextEditingController otherDegreeController = TextEditingController();

  /// CERTIFICATES PER DEGREE
  Map<String, PlatformFile?> degreeCertificates = {};

  /// EXPERIENCE
  final experiences = ["0-2 Years", "3-5 Years", "5+ Years"];
  String? selectedExperience;

  /// DAYS
  final days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
  List<String> selectedDays = [];

  /// TIME
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  /// MANUAL SERVICES (FOR OTHER)
  List<Map<String, TextEditingController>> manualServices = [
    {"service": TextEditingController(), "charge": TextEditingController()},
  ];

  /// SELECTED SERVICES (FROM CHECKBOX)
  Set<String> selectedServices = {};

  InputDecoration inputStyle(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.grey.shade200,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
  );

  Widget sectionTitle(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Text(
      text,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
    ),
  );

  Future<void> pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => isStart ? startTime = picked : endTime = picked);
    }
  }

  /// PICK CERTIFICATE
  Future<void> pickCertificate(String degree) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          degreeCertificates[degree] = result.files.first;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to pick file")));
    }
  }

  /// REMOVE CERTIFICATE
  void removeCertificate(String degree) {
    setState(() {
      degreeCertificates.remove(degree);
    });
  }

  List<Map<String, String>> getCombinedServices() {
    List<Map<String, String>> combined = [];
    for (var degree in selectedDegrees) {
      if (degree == "Other") continue;
      combined.addAll(degreeServices[degree] ?? []);
    }
    return combined;
  }

  /// DEGREE SELECTOR
  void openDegreeSelector() {
    List<String> tempSelected = List.from(selectedDegrees);

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Select Degrees",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...allDegrees.map(
                    (degree) => CheckboxListTile(
                      value: tempSelected.contains(degree),
                      title: Text(degree),
                      onChanged: (val) {
                        setModalState(() {
                          val!
                              ? tempSelected.add(degree)
                              : tempSelected.remove(degree);
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      onPressed: () {
                        setState(() {
                          selectedDegrees = tempSelected;
                          isOtherSelected = selectedDegrees.contains("Other");
                          selectedServices
                              .clear(); // reset services when degree changes
                        });
                        Navigator.pop(context);
                      },
                      child: const Text("Done"),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final combinedServices = getCombinedServices();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// HEADER
            Container(
              height: 95,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xff6EC6FF),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 35, left: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Doctor Personal Details",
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

            Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// BASIC INFO
                    sectionTitle("Basic Information"),
                    TextFormField(
                      decoration: inputStyle("Full Name"),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      decoration: inputStyle("Mobile Number"),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) => RegExp(r'^\d{10}$').hasMatch(v ?? "")
                          ? null
                          : "Enter 10-digit number",
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      decoration: inputStyle("Email ID"),
                      validator: (v) =>
                          RegExp(
                            r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$',
                          ).hasMatch(v ?? "")
                          ? null
                          : "Enter valid email",
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      decoration: inputStyle(
                        "Medical Council Registration Number",
                      ),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),

                    /// DEGREE
                    sectionTitle("Education & Qualification"),
                    InkWell(
                      onTap: openDegreeSelector,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          selectedDegrees.isEmpty
                              ? "Select Degrees"
                              : selectedDegrees.join("   "),
                        ),
                      ),
                    ),

                    if (isOtherSelected)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: TextFormField(
                          controller: otherDegreeController,
                          decoration: inputStyle("Enter Other Degree"),
                        ),
                      ),

                    const SizedBox(height: 10),

                    /// CERTIFICATE UPLOAD PER DEGREE
                    ...selectedDegrees.map((degree) {
                      final file = degreeCertificates[degree];

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            degree == "Other"
                                ? "Other (${otherDegreeController.text})"
                                : degree,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () => pickCertificate(degree),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.upload_file,
                                    color: Colors.blue,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      file == null
                                          ? "Upload $degree Certificate (PDF)"
                                          : file.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: file == null
                                            ? Colors.black
                                            : Colors.green.shade700,
                                      ),
                                    ),
                                  ),
                                  if (file != null)
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          removeCertificate(degree),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }),

                    /// EXPERIENCE
                    sectionTitle("Experience"),
                    DropdownButtonFormField(
                      decoration: inputStyle("Experience"),
                      items: experiences
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (v) => selectedExperience = v,
                    ),

                    /// DAYS
                    sectionTitle("Availability (Days)"),
                    Wrap(
                      spacing: 8,
                      children: days.map((d) {
                        final selected = selectedDays.contains(d);
                        return ChoiceChip(
                          label: Text(d),
                          selected: selected,
                          onSelected: (v) {
                            setState(() {
                              v ? selectedDays.add(d) : selectedDays.remove(d);
                            });
                          },
                        );
                      }).toList(),
                    ),

                    /// TIME
                    sectionTitle("Time Slot"),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => pickTime(true),
                            child: InputDecorator(
                              decoration: inputStyle("Start Time"),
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
                              decoration: inputStyle("End Time"),
                              child: Text(
                                endTime?.format(context) ?? "End Time",
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    /// SERVICES WITH CHECKBOX
                    sectionTitle("Services & Charges"),

                    if (combinedServices.isEmpty)
                      const Text("Select degree to view services"),

                    ...combinedServices.map((s) {
                      final serviceName = s["service"]!;
                      final charge = s["charge"]!;
                      final isChecked = selectedServices.contains(serviceName);

                      return CheckboxListTile(
                        value: isChecked,
                        title: Text(serviceName),
                        subtitle: Text("₹$charge"),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              selectedServices.add(serviceName);
                            } else {
                              selectedServices.remove(serviceName);
                            }
                          });
                        },
                      );
                    }),

                    /// MANUAL SERVICES FOR OTHER
                    if (isOtherSelected)
                      ...manualServices.map((row) {
                        final index = manualServices.indexOf(row);
                        return Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: row["service"],
                                decoration: inputStyle("Service"),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: row["charge"],
                                keyboardType: TextInputType.number,
                                decoration: inputStyle("₹"),
                              ),
                            ),
                            if (index == manualServices.length - 1)
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () {
                                  setState(() {
                                    manualServices.add({
                                      "service": TextEditingController(),
                                      "charge": TextEditingController(),
                                    });
                                  });
                                },
                              ),
                          ],
                        );
                      }),

                    const SizedBox(height: 10),

                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          "Note: Charges may vary if additional services are provided during consultation.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontStyle: FontStyle.normal,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    const SizedBox(height: 30),

                    /// SAVE BUTTON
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
                            if (!_formKey.currentState!.validate()) return;

                            /// CHECK CERTIFICATE FOR EACH DEGREE
                            for (var d in selectedDegrees) {
                              if (d != "Other" &&
                                  !degreeCertificates.containsKey(d)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Please upload certificate for $d",
                                    ),
                                  ),
                                );
                                return;
                              }
                            }

                            /// CHECK AT LEAST ONE SERVICE SELECTED
                            if (selectedServices.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Please select at least one service",
                                  ),
                                ),
                              );
                              return;
                            }

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HomePage(),
                              ),
                            );
                          },
                          child: const Text("Save"),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
