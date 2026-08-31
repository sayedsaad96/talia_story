import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../content/models/age_band.dart';
import '../../../core/widgets/parent_gate.dart';
import '../../../user/models/language_preference.dart';
import '../../../user/repositories/user_state_repository.dart';
import '../domain/parent_settings_cubit.dart';

class ParentSettingsScreen extends StatelessWidget {
  const ParentSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ParentSettingsCubit(context.read<UserStateRepository>()),
      child: const _ParentSettingsView(),
    );
  }
}

class _ParentSettingsView extends StatelessWidget {
  const _ParentSettingsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.parentSettingsTitle)),
      body: BlocBuilder<ParentSettingsCubit, ParentSettingsState>(
        builder: (context, state) {
          final ageLabel = switch (state.preferences.ageBand) {
            AgeBand.age4to5 => l10n.ageBand4to5,
            AgeBand.age6to7 => l10n.ageBand6to7,
            AgeBand.age8plus => l10n.ageBand8plus,
          };
          final languageLabel = switch (state.preferences.languagePreference) {
            LanguagePreference.egyptianArabic => l10n.languageEgyptian,
            LanguagePreference.msa => l10n.languageMsa,
            LanguagePreference.both => l10n.languageDual,
          };
          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.child_care_rounded),
                title: Text(l10n.parentSettingsAge),
                subtitle: Text(ageLabel),
                onTap: () => _changeAge(context),
              ),
              ListTile(
                leading: const Icon(Icons.translate_rounded),
                title: Text(l10n.parentSettingsLanguage),
                subtitle: Text(languageLabel),
                onTap: () => _changeLanguage(context),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: Text(l10n.parentSettingsAbout),
                onTap: () => _showStaticInfo(
                  context,
                  l10n.parentSettingsAbout,
                  'حكاية طاليا هو تطبيق حكايات عائلية أصلي بالعربي، بيقرب الأهل والأطفال من بعض قبل النوم.',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l10n.parentSettingsPrivacy),
                onTap: () => _showStaticInfo(
                  context,
                  l10n.parentSettingsPrivacy,
                  'إحنا مش بنجمع بيانات شخصية عن طفلك. التفضيلات والمفضلة بتُحفظ على جهازك بس.',
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _changeAge(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final approved = await showParentGate(context);
    if (!approved || !context.mounted) return;
    final cubit = context.read<ParentSettingsCubit>();
    final selected = await showModalBottomSheet<AgeBand>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(title: Text(l10n.ageBand4to5), onTap: () => Navigator.pop(context, AgeBand.age4to5)),
            ListTile(title: Text(l10n.ageBand6to7), onTap: () => Navigator.pop(context, AgeBand.age6to7)),
            ListTile(title: Text(l10n.ageBand8plus), onTap: () => Navigator.pop(context, AgeBand.age8plus)),
          ],
        ),
      ),
    );
    if (selected != null) await cubit.setAgeBand(selected);
  }

  Future<void> _changeLanguage(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final approved = await showParentGate(context);
    if (!approved || !context.mounted) return;
    final cubit = context.read<ParentSettingsCubit>();
    final selected = await showModalBottomSheet<LanguagePreference>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(l10n.languageEgyptian),
              onTap: () => Navigator.pop(context, LanguagePreference.egyptianArabic),
            ),
            ListTile(
              title: Text(l10n.languageMsa),
              onTap: () => Navigator.pop(context, LanguagePreference.msa),
            ),
            ListTile(
              title: Text(l10n.languageDual),
              onTap: () => Navigator.pop(context, LanguagePreference.both),
            ),
          ],
        ),
      ),
    );
    if (selected != null) await cubit.setLanguagePreference(selected);
  }

  void _showStaticInfo(BuildContext context, String title, String body) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonOk)),
        ],
      ),
    );
  }
}
