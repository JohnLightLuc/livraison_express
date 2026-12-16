import '../tokens/app_tokens.dart';
import 'app_color_hex.dart';
import 'app_vehicle_kind.dart';

/// Génère le SVG d'un véhicule aux couleurs du thème courant.
abstract final class AppVehicleSvg {
  /// SVG complet (viewBox 72 × 52) de [kind] pour les [tokens] donnés.
  static String of(AppVehicleKind kind, AppTokens tokens) {
    final accent = tokens.accent.hex;
    final brand = tokens.brand.hex;
    final tint = tokens.brandTint.hex;
    final ink = tokens.ink.hex;
    final wheel = tokens.surface200.hex;
    final stroke =
        'fill="none" stroke="$ink" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"';
    final wheelAttrs = 'fill="$wheel" stroke="$ink" stroke-width="2.4"';
    final body = switch (kind) {
      AppVehicleKind.moto =>
        '''
<rect x="3" y="10" width="19" height="16" rx="3" fill="$accent"/>
<path d="M20 36C20 28 26 26 32 26H44C48 26 50 28 52 32L57 38H20Z" fill="$brand"/>
<rect x="24" y="21" width="18" height="5" rx="2.5" fill="$ink"/>
<path d="M52 32L50 17H43" $stroke/>
<circle cx="17" cy="39" r="8" $wheelAttrs/><circle cx="56" cy="39" r="8" $wheelAttrs/>
<circle cx="17" cy="39" r="2.5" fill="$ink"/><circle cx="56" cy="39" r="2.5" fill="$ink"/>''',
      AppVehicleKind.tricycle =>
        '''
<rect x="30" y="14" width="38" height="24" rx="3" fill="$accent"/>
<path d="M38 21H60M38 27H55" $stroke opacity="0.35"/>
<path d="M12 42L20 27H31" $stroke/><path d="M20 27L17 16H10" $stroke/>
<circle cx="12" cy="41" r="7" $wheelAttrs/><circle cx="52" cy="41" r="7" $wheelAttrs/>
<circle cx="12" cy="41" r="2.2" fill="$ink"/><circle cx="52" cy="41" r="2.2" fill="$ink"/>''',
      AppVehicleKind.car =>
        '''
<path d="M5 36L9 26C10 23 12 22 15 22H43C47 22 49 24 51 28L58 30C61 31 63 33 63 36V40H5Z" fill="$brand"/>
<path d="M15 25H29V31H12ZM33 25H43L47 31H33Z" fill="$tint"/>
<circle cx="19" cy="41" r="7" $wheelAttrs/><circle cx="50" cy="41" r="7" $wheelAttrs/>
<circle cx="19" cy="41" r="2.2" fill="$ink"/><circle cx="50" cy="41" r="2.2" fill="$ink"/>''',
    };
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 72 52">$body</svg>';
  }
}
