import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:football_data/football_data.dart';

/// A player-name autocomplete + submit button, shared by every game whose
/// answer is "name a footballer" (Team Intersection, Guess the Player) —
/// searches [players] client-side rather than re-querying the repository
/// on every keystroke (see `allFootballPlayersProvider`'s doc comment),
/// sorted by [FootballPlayer.recognizability] so well-known names surface
/// first among ambiguous matches.
class PlayerGuessForm extends StatefulWidget {
  const PlayerGuessForm({
    required this.players,
    required this.answerLabel,
    required this.submitLabel,
    required this.onSubmit,
    super.key,
  });

  final List<FootballPlayer> players;
  final String answerLabel;
  final String submitLabel;
  final Future<void> Function(FootballPlayer selected) onSubmit;

  @override
  State<PlayerGuessForm> createState() => _PlayerGuessFormState();
}

class _PlayerGuessFormState extends State<PlayerGuessForm> {
  FootballPlayer? _selected;
  bool _isSubmitting = false;

  Iterable<FootballPlayer> _options(TextEditingValue textEditingValue) {
    final query = textEditingValue.text.trim().toLowerCase();
    if (query.length < 2) return const Iterable<FootballPlayer>.empty();
    final matches =
        widget.players
            .where((player) => player.fullName.toLowerCase().contains(query))
            .toList()
          ..sort((a, b) => b.recognizability.compareTo(a.recognizability));
    return matches.take(8);
  }

  Future<void> _submit() async {
    final selected = _selected;
    if (selected == null || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    await widget.onSubmit(selected);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Autocomplete<FootballPlayer>(
          displayStringForOption: (player) => player.fullName,
          optionsBuilder: _options,
          onSelected: (player) => setState(() => _selected = player),
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            return AppTextField(
              label: widget.answerLabel,
              controller: controller,
              focusNode: focusNode,
              onChanged: (_) => setState(() => _selected = null),
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: widget.submitLabel,
          isLoading: _isSubmitting,
          onPressed: _selected == null ? null : _submit,
        ),
      ],
    );
  }
}
