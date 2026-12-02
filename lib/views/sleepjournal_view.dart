import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../presenters/sleepjournal_presenter.dart';
import '../models/sleepjournal_model.dart';
import '../views/app_top_bar.dart';

class SleepJournalView extends StatefulWidget {
  const SleepJournalView({super.key});

  @override
  State<SleepJournalView> createState() => _SleepJournalViewState();
}

class _SleepJournalViewState extends State<SleepJournalView> {
  final SleepJournalPresenter _sleepJournalPresenter = SleepJournalPresenter();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadJournals();
  }

  Future<void> _loadJournals() async {
    try {
      await _sleepJournalPresenter.loadJournals();

      if (!mounted) return;
      setState(() {});
    } catch (e) {
      debugPrint('Error loading journals: $e');
    }
  }

  Future<void> _showAddJournalDialog() async {
    final titleController = TextEditingController();
    final contentController = TextEditingController();

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('New sleep journal'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title of entry',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: contentController,
                    maxLines: 6,
                    minLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Journal entry',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if(titleController.text.trim().isEmpty ||
                contentController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please enter the title and contents of this journal',
                      ),
                    ),
                  );
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Save entry'),
            ),
          ],
        );
      },
    );

    if(shouldSave == true && mounted){
      await _sleepJournalPresenter.addJournal(
        title: titleController.text.trim(),
        content: contentController.text.trim(),
      );
      if (!mounted) return;
      setState(() {});
    }
  }
  Future<void> _showEditJournalDialog(SleepJournal journal) async {
    final titleController = TextEditingController(text: journal.title);
    final contentController = TextEditingController(text: journal.content);
    
    final shouldEdit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit sleep journal'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title of entry',
                      border: OutlineInputBorder(),
                    )
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: contentController,
                    maxLines: 6,
                    minLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Content of entry',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              }, 
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if(titleController.text.trim().isEmpty ||
                contentController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please enter the new title and contents of this journal',
                      )
                    )
                  );
                  return;
              }
              Navigator.pop(dialogContext, true);
              },
              child: const Text('Save changes'),
            )
          ]
        );
      }
    );
    if(shouldEdit == true && mounted){
      await _sleepJournalPresenter.editJournal(
        journal: journal,
        newTitle: titleController.text.trim(),
        newContent: contentController.text.trim(),
        originalDate: journal.journalDate,
      );
      if(!mounted) return;
      setState(() {});
    }
  }

  void _deleteJournal(SleepJournal journal){
    setState(() {
      _sleepJournalPresenter.deleteJournals(journal);
    });
  }

  Widget _buildJournalCard(SleepJournal journal){
    final formattedDate = DateFormat(
      'MMMM dd, yyyy | h:mm a',
    ).format(journal.journalDate);
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          journal.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formattedDate,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(journal.content),
            ],
          ),
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
          IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Delete Entry',
          onPressed: () => _deleteJournal(journal),
        ),
        IconButton(
          icon: const Icon(Icons.edit),
          tooltip: 'Edit Entry',
          onPressed: () => _showEditJournalDialog(journal),
        ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build( BuildContext context){
    final journals = _sleepJournalPresenter.searchJournals(
      _searchQuery,
    );
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Sleep Journal',
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value){
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Row(
            children: [
              //card for total word count across all journals
              Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(Icons.text_fields),
                  const SizedBox(height: 8),
                  Text(
                    'Total Word Count',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${_sleepJournalPresenter.allWordCount}',
                    style: const TextStyle(fontSize: 18,)
                  ),
                ],
              ),
            ),
          ),
              ),
              // card for unique days with journals written
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(Icons.calendar_today),
                        const SizedBox(height: 8),
                        const Text(
                          'Days written',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,  
                          )
                        ),
                        Text(
                          '${_sleepJournalPresenter.daysWrittenJournals}',
                          style: const TextStyle(fontSize: 18)
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: journals.isEmpty
            ? Center(
              child: Text(_searchQuery.isEmpty
              ? 'No existing journal entries'
              : 'No journal entries matching your search',
              textAlign: TextAlign.center,
              ),
            )
            : ListView.builder(
              itemCount: journals.length,
              itemBuilder: (context, index) {
                return _buildJournalCard(journals[index]);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddJournalDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}