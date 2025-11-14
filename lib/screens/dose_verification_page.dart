import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/patient_database.dart';
import '../services/ai_dose_calc.dart';

/// Detail page opened from "To be verified"
class DoseVerificationPage extends StatefulWidget {
  final FinalPrescription queueItem;
  final Patient patient;
  final PatientVitals? vitals; // optional (if you want to show vitals snapshot)

  const DoseVerificationPage({
    super.key,
    required this.queueItem,
    required this.patient,
    this.vitals,
  });

  @override
  State<DoseVerificationPage> createState() => _DoseVerificationPageState();
}

class _DoseVerificationPageState extends State<DoseVerificationPage> {
  late final DoseCalcResult _aiDose;
  final TextEditingController _manualDose = TextEditingController();
  bool _editMode = false;

  @override
  void initState() {
    super.initState();
    _aiDose = calculateDemoDose(
      patient: widget.patient,
      vitals:
          widget.vitals ??
          PatientVitals(
            date: widget.queueItem.date,
            temperature: '-',
            bloodPressure: '-',
            heartRate: '-',
            oxygenSaturation: '-',
            urineOutput: '-',
            creatinine: '-',
            egfr: '-',
            lactate: '-',
            wbc: '-',
            condition: '-',
          ),
      medicineName: widget.queueItem.medicine,
    );
  }

  void _approvePlan() {
    final approved = VerifiedPlan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: widget.queueItem.patientId,
      patientName: widget.queueItem.patientName,
      date: widget.queueItem.date,
      medicine: widget.queueItem.medicine,
      doseText: _aiDose.doseText,
      rationale: _aiDose.explanation,
    );

    final db = PatientDatabase.instance;
    db.addVerifiedPlan(approved);
    db.removeFromQueue(widget.queueItem.id);

    Navigator.pop(context, true); // back to Pharmacist main (refresh)
  }

  void _requestChange() {
    setState(() => _editMode = true);
  }

  void _saveManual() {
    final text = _manualDose.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the new dosage.'),
          backgroundColor: Color(0xFF0066CC),
        ),
      );
      return;
    }

    final approved = VerifiedPlan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: widget.queueItem.patientId,
      patientName: widget.queueItem.patientName,
      date: widget.queueItem.date,
      medicine: widget.queueItem.medicine,
      doseText: text,
      rationale:
          'Pharmacist-edited dose based on request to change. AI suggestion was "${_aiDose.doseText}".',
    );

    final db = PatientDatabase.instance;
    db.addVerifiedPlan(approved);
    db.removeFromQueue(widget.queueItem.id);

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.patient;
    final v = widget.vitals;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dose Verification',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0066CC),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Patient + med summary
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
                          fontSize: 22,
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
                          _infoChip('${p.weight} kg'),
                          _infoChip('${p.bloodType}'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Medicine Info
                const Text(
                  'Medication Details',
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
                          color: const Color(0xFFFFF9E6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          'Medicine: ${widget.queueItem.medicine}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFF6F00),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _medicineRow(
                        'Doctor Input',
                        widget.queueItem.doctorMedicine,
                      ),
                      const SizedBox(height: 8),
                      _medicineRow(
                        'Doctor Rationale',
                        widget.queueItem.rationale,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Vitals snapshot
                if (v != null) ...[
                  const Text(
                    'Patient Condition Snapshot',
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
                        _vitalsRow('🌡️ Temperature', '${v.temperature} °C'),
                        _vitalsRow('💓 Blood Pressure', v.bloodPressure),
                        _vitalsRow('❤️ Heart Rate', '${v.heartRate} bpm'),
                        _vitalsRow('💨 SpO₂', '${v.oxygenSaturation} %'),
                        const SizedBox(height: 8),
                        _vitalsRow('🧪 Lactate', '${v.lactate} mmol/L'),
                        _vitalsRow('🩸 WBC', '${v.wbc} ×10⁹/L'),
                        _vitalsRow('🔬 Creatinine', '${v.creatinine} mg/dL'),
                        _vitalsRow('📊 eGFR', v.egfr),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFC8E6C9),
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
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                v.condition,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF333333),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // AI Dose Calculation
                const Text(
                  'AI Dose Calculation',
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
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFBBDEFB),
                      width: 1.5,
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF0066CC),
                            width: 1.5,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Text(
                          'Suggested Dose: ${_aiDose.doseText}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0066CC),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _aiDose.explanation,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF333333),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Action buttons
                if (!_editMode) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _requestChange,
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
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Text(
                              'Request Change',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0066CC),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _approvePlan,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0066CC),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Text(
                              'Approve Plan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  const Text(
                    'Enter New Dosage',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _manualDose,
                    minLines: 3,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'e.g. 1 g IV q8h',
                      hintStyle: TextStyle(color: Colors.grey[400]),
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
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveManual,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0066CC),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          'Save and Done',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),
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
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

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

  Widget _medicineRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF666666),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF333333),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _vitalsRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF666666),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0066CC),
            ),
          ),
        ],
      ),
    );
  }
}
