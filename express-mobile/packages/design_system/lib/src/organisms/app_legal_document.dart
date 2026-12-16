import 'package:flutter/material.dart';

import '../atoms/app_legal_section.dart';
import '../context/app_context_x.dart';
import '../tokens/app_spacing.dart';

/// Texte juridique défilant : introduction puis sections numérotées.
class AppLegalDocument extends StatelessWidget {
  /// Crée le document ; [updated] indique la date de dernière mise à jour.
  const AppLegalDocument({
    required this.intro,
    required this.sections,
    required this.updated,
    super.key,
  });

  /// Paragraphe d'introduction.
  final String intro;

  /// Sections du texte.
  final List<AppLegalSection> sections;

  /// Mention de mise à jour.
  final String updated;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
    children: [
      Text(updated.toUpperCase(), style: context.text.caption),
      const SizedBox(height: AppSpacing.s3),
      Text(intro, style: context.text.body),
      for (var i = 0; i < sections.length; i++) ...[
        const SizedBox(height: AppSpacing.s5),
        Text('${i + 1}. ${sections[i].title}', style: context.text.title),
        const SizedBox(height: AppSpacing.s2),
        Text(sections[i].body, style: context.text.bodyMuted),
      ],
    ],
  );
}
