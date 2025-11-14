import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/patient_database.dart';
import 'medication_recommendation_page.dart';

class CurrentConditionPage extends StatefulWidget {
  final Patient patient;
  const CurrentConditionPage({super.key, required this.patient});

  @override
  State<CurrentConditionPage> createState() => _CurrentConditionPageState();
}

class _CurrentConditionPageState extends State<CurrentConditionPage> {
  final _formKey = GlobalKey<FormState>();

  final _date = TextEditingController();
  final _temp = TextEditingController();
  final _bp = TextEditingController();
  final _hr = TextEditingController();
  final _spo2 = TextEditingController();
  final _urine = TextEditingController();
  final _cr = TextEditingController();
  final _egfr = TextEditingController();
  final _lact = TextEditingController();
  final _wbc = TextEditingController();
  final _cond = TextEditingController();

  @override
  void dispose() {
    _date.dispose();
    _temp.dispose();
    _bp.dispose();
    _hr.dispose();
    _spo2.dispose();
    _urine.dispose();
    _cr.dispose();
    _egfr.dispose();
    _lact.dispose();
    _wbc.dispose();
    _cond.dispose();
    super.dispose();
  }

  void _home() => Navigator.of(context).popUntil((r) => r.isFirst);

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final v = PatientVitals(
      date: _date.text.trim(),
      temperature: _temp.text.trim(),
      bloodPressure: _bp.text.trim(),
      heartRate: _hr.text.trim(),
      oxygenSaturation: _spo2.text.trim(),
      urineOutput: _urine.text.trim(),
      creatinine: _cr.text.trim(),
      egfr: _egfr.text.trim(),
      lactate: _lact.text.trim(),
      wbc: _wbc.text.trim(),
      condition: _cond.text.trim(),
    );

    PatientDatabase.instance.addConditionRecord(
      PatientConditionRecord(patientId: widget.patient.id, vitals: v),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            MedicationRecommendationPage(patient: widget.patient, vitals: v),
      ),
    );
  }

  Widget _vField(TextEditingController c, String label, {TextInputType? kb}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        keyboardType: kb,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Color(0xFF0066CC),
            fontWeight: FontWeight.w500,
          ),
          filled: true,
          fillColor: const Color(0xFFF5F9FF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF0066CC), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Please enter $label' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.patient;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Patient's Current Condition",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0066CC),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      "Patient's Current Condition",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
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
                          spacing: 20,
                          runSpacing: 8,
                          children: [
                            _infoChip('Ward: ${p.wardRoomNo}'),
                            _infoChip('Age: ${p.age}'),
                            _infoChip('Height: ${p.height} cm'),
                            _infoChip('Weight: ${p.weight} kg'),
                            _infoChip('Blood: ${p.bloodType}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Vital Signs & Lab Results',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _vField(_date, 'Date (e.g. 2025-11-10)'),
                  _vField(_temp, 'Temperature (°C)', kb: TextInputType.number),
                  _vField(_bp, 'Blood Pressure (e.g. 120/80 mmHg)'),
                  _vField(_hr, 'Heart Rate (bpm)', kb: TextInputType.number),
                  _vField(
                    _spo2,
                    'Oxygen Saturation (SpO₂ %)',
                    kb: TextInputType.number,
                  ),
                  _vField(
                    _urine,
                    'Urine Output (mL/hr)',
                    kb: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Laboratory Values',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _vField(
                    _cr,
                    'Serum Creatinine (mg/dL)',
                    kb: TextInputType.number,
                  ),
                  _vField(
                    _egfr,
                    'eGFR (mL/min/1.73m²)',
                    kb: TextInputType.number,
                  ),
                  _vField(_lact, 'Lactate (mmol/L)', kb: TextInputType.number),
                  _vField(_wbc, 'WBC (10⁹/L)', kb: TextInputType.number),
                  const SizedBox(height: 12),
                  const Text(
                    'Clinical Notes',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _cond,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Condition of the patient',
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
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please describe the patient condition'
                        : null,
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0066CC),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              'Submit',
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
                            padding: EdgeInsets.symmetric(vertical: 16),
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
                  const SizedBox(height: 12),
                ],
              ),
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
}
