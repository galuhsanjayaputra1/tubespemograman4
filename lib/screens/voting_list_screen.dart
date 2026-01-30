import 'package:flutter/material.dart';
import '../models/voting_model.dart';
import '../services/voting_service.dart';
import '../widgets/voting_card.dart';
import 'voting_detail_screen.dart';

class VotingListScreen extends StatefulWidget {
  const VotingListScreen({super.key});

  @override
  State<VotingListScreen> createState() => _VotingListScreenState();
}

class _VotingListScreenState extends State<VotingListScreen> {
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
      final votings = await _votingService.getAvailableVoting();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Voting'),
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
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VotingDetailScreen(
                                votingId: voting.id,
                              ),
                            ),
                          ).then((_) => _loadVotings());
                        },
                      );
                    },
                  ),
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
            'Belum ada voting tersedia',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tarik ke bawah untuk refresh',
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
