// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/voting_model.dart';
import '../../services/voting_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class VotingFormScreen extends StatefulWidget {
  final Voting? voting;

  const VotingFormScreen({super.key, this.voting});

  @override
  State<VotingFormScreen> createState() => _VotingFormScreenState();
}

class _VotingFormScreenState extends State<VotingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _votingService = VotingService();
  
  DateTime? _startDate;
  DateTime? _endDate;
  List<String> _selectedCategories = [];
  bool _isLoading = false;

  bool get isEdit => widget.voting != null;

  @override
  void initState() {
    super.initState();
    if (isEdit) {
      _titleController.text = widget.voting!.title;
      _descriptionController.text = widget.voting!.description ?? '';
      _startDate = widget.voting!.startDate;
      _endDate = widget.voting!.endDate;
      _selectedCategories = widget.voting!.allowedCategories ?? [];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime(BuildContext context, bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date == null) return;
    if (!mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null) return;
    if (!mounted) return;

    final dateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    setState(() {
      if (isStart) {
        _startDate = dateTime;
      } else {
        _endDate = dateTime;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal satu kategori'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (isEdit) {
        await _votingService.updateVoting(
          id: widget.voting!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          startDate: _startDate,
          endDate: _endDate,
          categories: _selectedCategories,
        );
      } else {
        await _votingService.createVoting(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          startDate: _startDate,
          endDate: _endDate,
          categories: _selectedCategories,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Voting berhasil ${isEdit ? "diupdate" : "dibuat"}'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Voting' : 'Buat Voting'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            CustomTextField(
              label: 'Judul Voting',
              hint: 'Masukkan judul voting',
              controller: _titleController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Judul tidak boleh kosong';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 20),
            
            CustomTextField(
              label: 'Deskripsi',
              hint: 'Masukkan deskripsi voting',
              controller: _descriptionController,
              maxLines: 3,
            ),
            
            const SizedBox(height: 20),
            
            // Start Date
            const Text(
              'Tanggal Mulai',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _selectDateTime(context, true),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.indigo),
                    const SizedBox(width: 12),
                    Text(
                      _startDate != null
                          ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year} ${_startDate!.hour.toString().padLeft(2, '0')}:${_startDate!.minute.toString().padLeft(2, '0')}'
                          : 'Pilih tanggal mulai',
                      style: TextStyle(
                        color: _startDate != null ? Colors.black87 : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // End Date
            const Text(
              'Tanggal Selesai',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _selectDateTime(context, false),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.indigo),
                    const SizedBox(width: 12),
                    Text(
                      _endDate != null
                          ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year} ${_endDate!.hour.toString().padLeft(2, '0')}:${_endDate!.minute.toString().padLeft(2, '0')}'
                          : 'Pilih tanggal selesai',
                      style: TextStyle(
                        color: _endDate != null ? Colors.black87 : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Categories
            const Text(
              'Kategori yang Diizinkan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            ...AppConstants.userCategories.map((category) {
              return CheckboxListTile(
                title: Text(category),
                value: _selectedCategories.contains(category),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _selectedCategories.add(category);
                    } else {
                      _selectedCategories.remove(category);
                    }
                  });
                },
                activeColor: Colors.indigo,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                tileColor: Colors.grey[100],
              );
            }),
            
            const SizedBox(height: 32),
            
            CustomButton(
              text: isEdit ? 'Update Voting' : 'Buat Voting',
              onPressed: _submit,
              isLoading: _isLoading,
              icon: isEdit ? Icons.save : Icons.add,
            ),
          ],
        ),
      ),
    );
  }
}
