// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../models/voting_model.dart';
import '../services/voting_service.dart';
import '../widgets/custom_button.dart';

class VotingDetailScreen extends StatefulWidget {
  final int votingId;

  const VotingDetailScreen({super.key, required this.votingId});

  @override
  State<VotingDetailScreen> createState() => _VotingDetailScreenState();
}

class _VotingDetailScreenState extends State<VotingDetailScreen> {
  final _votingService = VotingService();
  Voting? _voting;
  int? _selectedOptionId;
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadVoting();
  }

  Future<void> _loadVoting() async {
    setState(() => _isLoading = true);
    try {
      final voting = await _votingService.getVotingById(widget.votingId);
      if (mounted) {
        setState(() {
          _voting = voting;
          _isLoading = false;
        });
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

  Future<void> _submitVote() async {
    if (_selectedOptionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih opsi voting terlebih dahulu'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Vote'),
        content: const Text(
          'Apakah Anda yakin dengan pilihan Anda? Vote tidak dapat diubah setelah disimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Vote'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isSubmitting = true);
      try {
        await _votingService.submitVote(widget.votingId, _selectedOptionId!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Vote berhasil disimpan. Terima kasih!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll('Exception: ', '')),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Voting')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_voting == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Voting')),
        body: const Center(child: Text('Voting tidak ditemukan')),
      );
    }

    final canVote = _voting!.isOpen && !_voting!.hasVoted;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Voting'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withAlpha((0.7 * 255).round()),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _voting!.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (_voting!.description != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _voting!.description!,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _voting!.isOpen
                        ? Colors.green
                        : Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _voting!.isOpen ? 'VOTING SEDANG BERJALAN' : 'VOTING DITUTUP',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Options
          Expanded(
            child: _voting!.options == null || _voting!.options!.isEmpty
                ? const Center(child: Text('Belum ada opsi voting'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _voting!.options!.length,
                    itemBuilder: (context, index) {
                      final option = _voting!.options![index];
                      final isSelected = _selectedOptionId == option.id;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : Colors.grey[300]!,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: InkWell(
                          onTap: canVote
                              ? () {
                                  setState(() {
                                    _selectedOptionId = option.id;
                                  });
                                }
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                if (option.imageUrl != null)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      option.imageUrl!,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Container(
                                        width: 60,
                                        height: 60,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.image),
                                      ),
                                    ),
                                  ),
                                if (option.imageUrl != null)
                                  const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    option.optionName,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                                if (canVote)
                                  Radio<int>(
                                    value: option.id,
                                    groupValue: _selectedOptionId,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedOptionId = value;
                                      });
                                    },
                                  ),
                                if (_voting!.hasVoted)
                                  const Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Submit Button
          if (canVote)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withAlpha((0.2 * 255).round()),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: CustomButton(
                text: 'Submit Vote',
                onPressed: _submitVote,
                isLoading: _isSubmitting,
                icon: Icons.how_to_vote,
              ),
            ),

          // Already Voted Message
          if (_voting!.hasVoted)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.green.withAlpha((0.1 * 255).round()),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 8),
                  Text(
                    'Anda sudah melakukan voting',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

          // Closed Message
          if (_voting!.isClosed && !_voting!.hasVoted)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.red.withAlpha((0.1 * 255).round()),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.lock, color: Colors.red),
                  SizedBox(width: 8),
                  Text(
                    'Voting sudah ditutup',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
