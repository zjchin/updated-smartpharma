import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/patient_database.dart';
import '../services/medicine_rules.dart';
import 'pharmacist_page.dart';

class MedicationRecommendationPage extends StatefulWidget {
  final Patient patient;
  final PatientVitals vitals;
  const MedicationRecommendationPage({
    super.key,
    required this.patient,
    required this.vitals,
  });

  @override
  State<MedicationRecommendationPage> createState() =>
      _MedicationRecommendationPageState();
}

class _MedicationRecommendationPageState
    extends State<MedicationRecommendationPage> {
  final _medicineController = TextEditingController();
  MedicineCheckResult? _checkResult;
  String? _selectedAiMedicine;

  @override
  void dispose() {
    _medicineController.dispose();
    super.dispose();
  }

  void _verifyMedicine() {
    final text = _medicineController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the medicine required.'),
          backgroundColor: Color(0xFF0066CC),
        ),
      );
      return;
    }
    setState(() {
      _checkResult = checkMedicine(widget.patient, widget.vitals, text);
      _selectedAiMedicine = null;
    });
  }

  void _confirmAndSave() {
    if (_checkResult == null) return;

    if (!_checkResult!.isCorrect &&
        _checkResult!.suggestedMedicines.isNotEmpty &&
        _selectedAiMedicine == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please tick one AI-suggested medicine or verify again.',
          ),
          backgroundColor: Color(0xFF0066CC),
        ),
      );
      return;
    }

    final accepted = (!_checkResult!.isCorrect && _selectedAiMedicine != null)
        ? _selectedAiMedicine!
        : _medicineController.text.trim();

    final rx = FinalPrescription(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: widget.patient.id,
      patientName: widget.patient.name,
      wardRoomNo: widget.patient.wardRoomNo,
      date: widget.vitals.date,
      medicine: accepted,
      doctorMedicine: _medicineController.text.trim(),
      rationale: _checkResult!.explanation,
    );

    // Put into pharmacist queue
    PatientDatabase.instance.enqueueForVerification(rx);

    // Immediately go to PharmacistPage as new root
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const PharmacistPage()),
      (route) => false,
    );
  }

  void _home() => Navigator.of(context).popUntil((r) => r.isFirst);

  Widget _infoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF0066CC), width: 1),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Color(0xFF0066CC),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF666666),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.patient;
    final v = widget.vitals;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Medication Recommendation',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0066CC),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    'Medication Recommendation',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Patient Information Card
                const Text(
                  'Patient Information',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE3F2FD), Color(0xFFF5F9FF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFBBDEFB),
                      width: 1.5,
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0066CC),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          _infoChip('Ward: ${p.wardRoomNo}'),
                          _infoChip('Age: ${p.age}'),
                          _infoChip('${p.height} cm'),
                          _infoChip('${p.weight} kg'),
                          _infoChip('${p.bloodType}'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ICU Data Card
                const Text(
                  'ICU Data & Vitals',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFE0E0E0),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F9FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          'Date: ${v.date}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0066CC),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _infoRow('Temperature', '${v.temperature} °C'),
                      _infoRow('Blood Pressure', v.bloodPressure),
                      _infoRow('Heart Rate', '${v.heartRate} bpm'),
                      _infoRow('Oxygen Saturation', '${v.oxygenSaturation} %'),
                      _infoRow('Urine Output', '${v.urineOutput} mL/hr'),
                      const Divider(height: 16),
                      _infoRow('Creatinine', '${v.creatinine} mg/dL'),
                      _infoRow('eGFR', '${v.egfr} mL/min/1.73m²'),
                      _infoRow('Lactate', '${v.lactate} mmol/L'),
                      _infoRow('WBC', '${v.wbc} ×10⁹/L'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Clinical Notes
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9E6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFFFE082),
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Clinical Notes',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFF6F00),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        v.condition,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF333333),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Medicine Input
                const Text(
                  'Medicine Required',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _medicineController,
                  decoration: InputDecoration(
                    labelText: 'Enter medicine name (typed by doctor)',
                    labelStyle: const TextStyle(
                      color: Color(0xFF0066CC),
                      fontWeight: FontWeight.w500,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF5F9FF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFFE0E0E0),
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF0066CC),
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Verify & Home buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _verifyMedicine,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0066CC),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.0),
                          child: Text(
                            'Verify Medicine',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _home,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xFF0066CC),
                            width: 2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.0),
                          child: Text(
                            'Home',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0066CC),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // AI Assessment Result
                if (_checkResult != null) ...[
                  const Text(
                    'AI Assessment',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _checkResult!.isCorrect
                            ? const Color(0xFFC8E6C9)
                            : const Color(0xFFFFCDD2),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: _checkResult!.isCorrect
                                    ? const Color(0xFFE8F5E9)
                                    : const Color(0xFFFFEBEE),
                                borderRadius: BorderRadius.circular(50),
                              ),
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                _checkResult!.isCorrect
                                    ? Icons.check_circle
                                    : Icons.info,
                                color: _checkResult!.isCorrect
                                    ? const Color(0xFF2E7D32)
                                    : const Color(0xFFC62828),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _checkResult!.isCorrect
                                    ? 'Medicine Verified'
                                    : 'Review Required',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: _checkResult!.isCorrect
                                      ? const Color(0xFF2E7D32)
                                      : const Color(0xFFC62828),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _checkResult!.explanation,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF333333),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // AI Suggestions
                  if (!_checkResult!.isCorrect &&
                      _checkResult!.suggestedMedicines.isNotEmpty) ...[
                    const Text(
                      'AI Suggested Medicine(s)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._checkResult!.suggestedMedicines.map((m) {
                      final isSelected = _selectedAiMedicine == m;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFE3F2FD)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF0066CC)
                                : const Color(0xFFE0E0E0),
                            width: isSelected ? 2 : 1.5,
                          ),
                        ),
                        child: CheckboxListTile(
                          value: isSelected,
                          onChanged: (b) => setState(() {
                            _selectedAiMedicine = (b ?? false) ? m : null;
                          }),
                          title: Text(
                            m,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? const Color(0xFF0066CC)
                                  : const Color(0xFF333333),
                            ),
                          ),
                          activeColor: const Color(0xFF0066CC),
                          checkColor: Colors.white,
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _confirmAndSave,
                        icon: const Icon(Icons.save, size: 20),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.0),
                          child: Text(
                            'Confirm & Save',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0066CC),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                  ] else if (_checkResult!.isCorrect) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _confirmAndSave,
                        icon: const Icon(Icons.save, size: 20),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.0),
                          child: Text(
                            'Confirm & Save',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0066CC),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF9E6),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFFFE082),
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: const Text(
                      '⚠️ Prototype only — not medical advice.',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFFFF6F00),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
