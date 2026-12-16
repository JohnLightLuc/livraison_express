import '../tokens/app_tokens.dart';
import 'app_color_hex.dart';
import 'app_illustration_kind.dart';

/// Génère le SVG d'une scène aux couleurs du thème courant (viewBox 160 × 120).
abstract final class AppIllustrationSvg {
  /// SVG complet de [kind] pour les [tokens] donnés.
  static String of(AppIllustrationKind kind, AppTokens tokens) {
    final accent = tokens.accent.hex;
    final accentTint = tokens.accentTint.hex;
    final brand = tokens.brand.hex;
    final tint = tokens.brandTint.hex;
    final ink = tokens.ink.hex;
    final paper = tokens.surface200.hex;
    final danger = tokens.danger.hex;
    final dangerTint = tokens.dangerTint.hex;
    final stroke =
        'fill="none" stroke="$ink" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"';
    final scene = switch (kind) {
      AppIllustrationKind.parcel =>
        '''
<rect x="46" y="52" width="68" height="46" rx="7" fill="$accent"/>
<path d="M46 66H114" stroke="$ink" stroke-opacity="0.18" stroke-width="2"/>
<rect x="74" y="52" width="12" height="46" fill="$brand"/>
<path d="M80 52C70 40 56 44 60 52M80 52C90 40 104 44 100 52" $stroke/>
<rect x="46" y="52" width="68" height="46" rx="7" $stroke/>''',
      AppIllustrationKind.orders =>
        '''
<rect x="50" y="24" width="60" height="76" rx="9" fill="$paper" stroke="$ink" stroke-width="2.4"/>
<rect x="66" y="17" width="28" height="14" rx="5" fill="$brand"/>
<circle cx="64" cy="48" r="5" fill="$accent"/><path d="M75 48H98" $stroke/>
<circle cx="64" cy="66" r="5" fill="$accent"/><path d="M75 66H93" $stroke/>
<circle cx="64" cy="84" r="5" fill="$tint" stroke="$ink" stroke-width="2"/><path d="M75 84H96" $stroke opacity="0.4"/>''',
      AppIllustrationKind.earnings =>
        '''
<ellipse cx="96" cy="36" rx="14" ry="5" fill="$accent"/>
<path d="M82 36V44C82 47 89 49 96 49C103 49 110 47 110 44V36" fill="$accent" stroke="$ink" stroke-width="2.2"/>
<rect x="38" y="46" width="84" height="52" rx="11" fill="$brand"/>
<path d="M38 60H122" stroke="$ink" stroke-opacity="0.25" stroke-width="2"/>
<rect x="92" y="64" width="30" height="20" rx="8" fill="$tint" stroke="$ink" stroke-width="2.2"/>
<circle cx="104" cy="74" r="3.5" fill="$ink"/>
<rect x="38" y="46" width="84" height="52" rx="11" $stroke/>''',
      AppIllustrationKind.offline =>
        '''
<circle cx="80" cy="58" r="34" fill="$paper" stroke="$ink" stroke-width="2.4"/>
<path d="M64 44A22 22 0 1 0 96 44" fill="none" stroke="$brand" stroke-width="6" stroke-linecap="round"/>
<path d="M80 36V58" fill="none" stroke="$accent" stroke-width="6" stroke-linecap="round"/>
<path d="M122 30H134L122 44H134" $stroke stroke-width="2"/>''',
      AppIllustrationKind.pending =>
        '''
<path d="M58 28H102M58 98H102" $stroke stroke-width="4"/>
<path d="M62 28C62 52 80 54 80 63C80 72 62 74 62 98H98C98 74 80 72 80 63C80 54 98 52 98 28Z" fill="$tint" stroke="$ink" stroke-width="2.4" stroke-linejoin="round"/>
<path d="M68 90C72 80 88 80 92 90V94H68Z" fill="$accent"/>
<path d="M80 54V66" stroke="$accent" stroke-width="3" stroke-linecap="round"/>
<circle cx="124" cy="40" r="4" fill="$accent"/><circle cx="36" cy="70" r="3" fill="$brand"/>''',
      AppIllustrationKind.blocked =>
        '''
<path d="M80 22L112 34V60C112 78 98 92 80 100C62 92 48 78 48 60V34Z" fill="$dangerTint" stroke="$danger" stroke-width="2.6" stroke-linejoin="round"/>
<rect x="66" y="56" width="28" height="22" rx="5" fill="$danger"/>
<path d="M71 56V50C71 45 75 42 80 42C85 42 89 45 89 50V56" fill="none" stroke="$danger" stroke-width="3.2" stroke-linecap="round"/>
<circle cx="80" cy="66" r="3" fill="$paper"/>''',
      AppIllustrationKind.success =>
        '''
<circle cx="80" cy="58" r="32" fill="$brand"/>
<path d="M64 58L76 70L98 46" fill="none" stroke="$accent" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>
<circle cx="36" cy="38" r="4" fill="$accent"/><circle cx="124" cy="30" r="3" fill="$brand"/>
<rect x="120" y="76" width="9" height="9" rx="2" fill="$accent" transform="rotate(20 124 80)"/>
<rect x="30" y="76" width="8" height="8" rx="2" fill="$brand" transform="rotate(-18 34 80)"/>
<path d="M44 94L52 88" stroke="$accent" stroke-width="3" stroke-linecap="round"/>''',
      AppIllustrationKind.route =>
        '''
<path d="M42 90C42 62 74 80 80 58C86 36 118 52 118 34" fill="none" stroke="$brand" stroke-width="3" stroke-linecap="round" stroke-dasharray="2 8"/>
<circle cx="42" cy="92" r="8" fill="$paper" stroke="$ink" stroke-width="2.4"/><circle cx="42" cy="92" r="3" fill="$brand"/>
<path d="M118 20C110 20 105 26 105 33C105 42 118 54 118 54C118 54 131 42 131 33C131 26 126 20 118 20Z" fill="$accent" stroke="$ink" stroke-width="2.4" stroke-linejoin="round"/>
<circle cx="118" cy="33" r="4.5" fill="$paper"/>''',
      AppIllustrationKind.urgent =>
        '''
<path d="M88 20L52 66H78L70 100L108 52H82Z" fill="$accent" stroke="$ink" stroke-width="2.6" stroke-linejoin="round"/>
<path d="M30 46H46M24 62H42M32 78H46" $stroke stroke-width="2.4" opacity="0.45"/>''',
      AppIllustrationKind.standard =>
        '''
<circle cx="80" cy="60" r="34" fill="$paper" stroke="$ink" stroke-width="2.6"/>
<path d="M80 60V40M80 60L94 68" fill="none" stroke="$brand" stroke-width="4.5" stroke-linecap="round"/>
<circle cx="80" cy="60" r="4" fill="$accent"/>
<path d="M80 30V33M80 87V90M50 60H53M107 60H110" $stroke stroke-width="2"/>''',
      AppIllustrationKind.economy =>
        '''
<path d="M50 62L82 30H114V62L82 94Z" fill="$accent" stroke="$ink" stroke-width="2.6" stroke-linejoin="round"/>
<circle cx="100" cy="46" r="5" fill="$paper" stroke="$ink" stroke-width="2.2"/>
<path d="M72 78L92 58" fill="none" stroke="$brand" stroke-width="4" stroke-linecap="round"/>''',
    };
    return '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 120">
<circle cx="80" cy="58" r="50" fill="$accentTint" fill-opacity="0.55"/>
<ellipse cx="80" cy="106" rx="46" ry="5" fill="$tint"/>
$scene
</svg>''';
  }
}
