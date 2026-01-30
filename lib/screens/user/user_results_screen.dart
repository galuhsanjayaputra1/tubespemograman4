import 'package:flutter/material.dart';
import '../../models/voting_model.dart';
import '../../services/voting_service.dart';
import '../../widgets/voting_card.dart';
import '../results_screen.dart';

class UserResultsScreen extends StatefulWidget {
  const UserResultsScreen({super.key});

  @override
  State<UserResultsScreen> createState() => _UserResultsScreenState();
}

class _UserResultsScreenState extends State<UserResultsScreen> {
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
          // Filter only closed votings for results
          _votings = votings.where((v) => v.isClosed).toList();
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
        title: const Text('Hasil Voting'),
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
                              builder: (context) => ResultsScreen(
                                votingId: voting.id,
                              ),
                            ),
                          );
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
            Icons.bar_chart,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada hasil tersedia',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hasil akan tampil setelah voting ditutup',
            textAlign: TextAlign.center,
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
