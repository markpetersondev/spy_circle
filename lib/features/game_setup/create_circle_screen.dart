import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/entrance.dart';
import '../../features/game/application/game_providers.dart';
import '../../features/game/domain/models/game_location.dart';
import '../../features/game/domain/models/game_settings.dart';
import '../../theme/app_colors.dart';

/// Game setup: player names plus round settings, then Begin Briefing.
class CreateCircleScreen extends ConsumerStatefulWidget {
  const CreateCircleScreen({super.key});

  @override
  ConsumerState<CreateCircleScreen> createState() => _CreateCircleScreenState();
}

class _CreateCircleScreenState extends ConsumerState<CreateCircleScreen> {
  final List<TextEditingController> _nameControllers = [];
  final Random _random = Random();

  /// Per-field validation errors, aligned with [_nameControllers].
  List<String?> _fieldErrors = [];

  @override
  void initState() {
    super.initState();
    final List<String> savedNames = ref.read(playerNamesProvider);
    final List<String> initialNames = savedNames.isNotEmpty
        ? savedNames
        : List.filled(AppConstants.minPlayers, '');
    for (final String name in initialNames) {
      _nameControllers.add(TextEditingController(text: name));
    }
    _fieldErrors = List.filled(_nameControllers.length, null);
  }

  @override
  void dispose() {
    for (final TextEditingController controller in _nameControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  List<String> get _names =>
      _nameControllers.map((c) => c.text.trim()).toList(growable: false);

  void _addPlayer() {
    if (_nameControllers.length >= AppConstants.maxPlayers) {
      return;
    }
    setState(() {
      _nameControllers.add(TextEditingController());
      _fieldErrors = List.filled(_nameControllers.length, null);
    });
  }

  void _removePlayer(int index) {
    if (_nameControllers.length <= AppConstants.minPlayers) {
      return;
    }
    setState(() {
      _nameControllers.removeAt(index).dispose();
      _fieldErrors = List.filled(_nameControllers.length, null);
    });
  }

  /// Fills the field with a suggested code name not already in use.
  void _suggestName(int index) {
    final Set<String> taken =
        _names.map((n) => n.toLowerCase()).toSet();
    final List<String> available = AppConstants.suggestedAgentNames
        .where((n) => !taken.contains(n.toLowerCase()))
        .toList();
    if (available.isEmpty) {
      return;
    }
    setState(() {
      _nameControllers[index].text =
          available[_random.nextInt(available.length)];
      _fieldErrors[index] = null;
    });
  }

  bool _validate() {
    final List<String> names = _names;
    final List<String?> errors = List.filled(names.length, null);
    final Map<String, int> firstSeen = {};
    for (int i = 0; i < names.length; i++) {
      final String key = names[i].toLowerCase();
      if (names[i].isEmpty) {
        errors[i] = 'Name required';
      } else if (firstSeen.containsKey(key)) {
        errors[i] = 'Duplicate name';
      } else {
        firstSeen[key] = i;
      }
    }
    setState(() => _fieldErrors = errors);
    return errors.every((e) => e == null);
  }

  void _beginBriefing() {
    FocusScope.of(context).unfocus();
    if (!_validate()) {
      return;
    }
    final List<String> names = _names;
    final GameSettings settings = ref.read(settingsProvider);
    final String? error = ref
        .read(gameControllerProvider.notifier)
        .startNewGame(playerNames: names, settings: settings);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    ref.read(playerNamesProvider.notifier).state = names;
    Navigator.of(context).pushReplacementNamed(AppRoutes.game);
  }

  @override
  Widget build(BuildContext context) {
    final GameSettings settings = ref.watch(settingsProvider);
    final LocationPack pack = ref.watch(activePackProvider);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool canAdd = _nameControllers.length < AppConstants.maxPlayers;
    final bool canRemove = _nameControllers.length > AppConstants.minPlayers;

    return Scaffold(
      appBar: AppBar(title: const Text('CREATE CIRCLE')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  Entrance(
                    child: _SectionLabel(
                      label:
                          'AGENTS  •  ${_nameControllers.length}/${AppConstants.maxPlayers}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < _nameControllers.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PlayerNameField(
                        index: i,
                        controller: _nameControllers[i],
                        errorText: _fieldErrors[i],
                        canRemove: canRemove,
                        onSuggest: () => _suggestName(i),
                        onRemove: () => _removePlayer(i),
                        onChanged: () {
                          if (_fieldErrors[i] != null) {
                            setState(() => _fieldErrors[i] = null);
                          }
                        },
                      ),
                    ),
                  if (canAdd)
                    AppButton(
                      label: 'Add Player',
                      variant: AppButtonVariant.secondary,
                      icon: Icons.person_add_alt_outlined,
                      onPressed: _addPlayer,
                    ),
                  const SizedBox(height: 28),
                  const _SectionLabel(label: 'ROUND DURATION'),
                  const SizedBox(height: 12),
                  _DurationSelector(
                    selectedMinutes: settings.roundMinutes,
                    onSelected: (minutes) => ref
                        .read(settingsProvider.notifier)
                        .setRoundMinutes(minutes),
                  ),
                  const SizedBox(height: 28),
                  const _SectionLabel(label: 'LOCATION PACK'),
                  const SizedBox(height: 12),
                  AppCard(
                    borderColor: AppColors.primary.withValues(alpha: 0.6),
                    glowColor: AppColors.primary,
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withValues(alpha: 0.15),
                          ),
                          child: const Icon(Icons.map_outlined,
                              color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pack.name,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                pack.description,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.check_circle,
                            color: AppColors.primary, size: 22),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const _SectionLabel(label: 'OPTIONS'),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 4),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Randomize first questioner',
                              style: textTheme.bodyLarge),
                          value: settings.randomizeFirstQuestioner,
                          onChanged: (value) => ref
                              .read(settingsProvider.notifier)
                              .setRandomizeFirstQuestioner(value),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Haptics', style: textTheme.bodyLarge),
                          value: settings.hapticsEnabled,
                          onChanged: (value) => ref
                              .read(settingsProvider.notifier)
                              .setHapticsEnabled(value),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: AppButton(
                label: 'Begin Briefing',
                icon: Icons.folder_shared_outlined,
                pulse: true,
                onPressed: _beginBriefing,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 2,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _PlayerNameField extends StatelessWidget {
  const _PlayerNameField({
    required this.index,
    required this.controller,
    required this.errorText,
    required this.canRemove,
    required this.onSuggest,
    required this.onRemove,
    required this.onChanged,
  });

  final int index;
  final TextEditingController controller;
  final String? errorText;
  final bool canRemove;
  final VoidCallback onSuggest;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: (_) => onChanged(),
      textCapitalization: TextCapitalization.words,
      maxLength: 20,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        counterText: '',
        hintText: 'Player ${index + 1} name',
        errorText: errorText,
        prefixIcon: const Icon(Icons.person_outline,
            color: AppColors.textSecondary, size: 20),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Suggest a code name',
              icon: const Icon(Icons.casino_outlined,
                  color: AppColors.secondary, size: 20),
              onPressed: onSuggest,
            ),
            if (canRemove)
              IconButton(
                tooltip: 'Remove player',
                icon: const Icon(Icons.close,
                    color: AppColors.textSecondary, size: 20),
                onPressed: onRemove,
              ),
          ],
        ),
      ),
    );
  }
}

class _DurationSelector extends StatelessWidget {
  const _DurationSelector({
    required this.selectedMinutes,
    required this.onSelected,
  });

  final int selectedMinutes;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final int minutes in AppConstants.roundDurationOptionsMinutes)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: minutes != AppConstants.roundDurationOptionsMinutes.last
                    ? 10
                    : 0,
              ),
              child: _DurationChip(
                minutes: minutes,
                selected: minutes == selectedMinutes,
                onTap: () => onSelected(minutes),
              ),
            ),
          ),
      ],
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({
    required this.minutes,
    required this.selected,
    required this.onTap,
  });

  final int minutes;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$minutes minute round',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.18)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(
            '$minutes min',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
          ),
        ),
      ),
    );
  }
}
