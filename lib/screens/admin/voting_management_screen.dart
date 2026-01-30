import 'package:flutter/material.dart';
import '../../models/voting_model.dart';
import '../../services/voting_service.dart';
import '../../widgets/voting_card.dart';
import 'voting_form_screen.dart';
import 'option_management_screen.dart';

class VotingManagementScreen extends StatefulWidget {
  const VotingManagementScreen({super.key});

  @override
  State<VotingManagementScreen> createState() => _VotingManagementScreenState();
}

class _VotingManagementScreenState extends State<VotingManagementScreen> {
  final _votingService = VotingService();
  List<Voting> _votings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVotings();
  }

  Future<void> _loadVotings() async {
    setState(() => _isLoading = true);
    try {
      final votings = await _votingService.getAllVoting();
      if (mounted) {
        setState(() {
          _votings = votings;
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

  Future<void> _deleteVoting(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Voting'),
        content: const Text('Apakah Anda yakin ingin menghapus voting ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _votingService.deleteVoting(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Voting berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
          _loadVotings();
        }
      } catch (e) {
        if (mounted) {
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

  Future<void> _toggleStatus(Voting voting) async {
    final newStatus = voting.isOpen ? 'closed' : 'open';
    try {
      await _votingService.updateVotingStatus(voting.id, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Voting berhasil ${voting.isOpen ? "ditutup" : "dibuka"}'),
            backgroundColor: Colors.green,
          ),
        );
        _loadVotings();
      }
    } catch (e) {
      if (mounted) {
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
        title: const Text('Manajemen Voting'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _votings.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadVotings,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _votings.length,
                    itemBuilder: (context, index) {
                      final voting = _votings[index];
                      return VotingCard(
                        voting: voting,
                        showAdminActions: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OptionManagementScreen(voting: voting),
                            ),
                          ).then((_) => _loadVotings());
                        },
                        onEdit: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VotingFormScreen(voting: voting),
                            ),
                          ).then((_) => _loadVotings());
                        },
                        onDelete: () => _deleteVoting(voting.id),
                        onToggleStatus: () => _toggleStatus(voting),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const VotingFormScreen(),
            ),
          ).then((_) => _loadVotings());
        },
        icon: const Icon(Icons.add),
        label: const Text('Buat Voting'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada voting',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap tombol + untuk membuat voting baru',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
