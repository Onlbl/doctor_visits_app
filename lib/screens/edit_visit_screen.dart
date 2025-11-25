import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/visit_model.dart';
import '../services/firestore_service.dart';

class EditVisitScreen extends StatefulWidget {
  final VisitModel? visit;

  const EditVisitScreen({super.key, this.visit});

  @override
  State<EditVisitScreen> createState() => _EditVisitScreenState();
}

class _EditVisitScreenState extends State<EditVisitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _specialistController = TextEditingController();
  final _diagnosisController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.visit != null) {
      _specialistController.text = widget.visit!.specialist;
      _diagnosisController.text = widget.visit!.diagnosis;
      _selectedDate = widget.visit!.date;
    }
  }

  Future<void> _saveVisit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (widget.visit == null) {
        await _firestoreService.addVisit(
          specialist: _specialistController.text,
          date: _selectedDate,
          diagnosis: _diagnosisController.text,
        );
      } else {
        await _firestoreService.updateVisit(
          id: widget.visit!.id,
          specialist: _specialistController.text,
          date: _selectedDate,
          diagnosis: _diagnosisController.text,
        );
      }
      if (mounted) Navigator.pop(context); // Закриваємо екран
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Помилка: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.visit == null ? 'Новий візит' : 'Редагування')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _specialistController,
                decoration: const InputDecoration(labelText: 'Спеціаліст (напр. Стоматолог)'),
                validator: (val) => val!.isEmpty ? 'Введіть спеціаліста' : null,
              ),
              const SizedBox(height: 16),

              // Вибір дати
              ListTile(
                title: Text('Дата візиту: ${DateFormat('dd.MM.yyyy').format(_selectedDate)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _diagnosisController,
                decoration: const InputDecoration(labelText: 'Діагноз / Рекомендації'),
                maxLines: 3,
                validator: (val) => val!.isEmpty ? 'Заповніть це поле' : null,
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isLoading ? null : _saveVisit,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Зберегти', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}