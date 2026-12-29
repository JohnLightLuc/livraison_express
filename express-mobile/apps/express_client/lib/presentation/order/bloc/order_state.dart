import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/order/delivery_mode.dart';
import '../../../domain/entities/order/order_field.dart';
import '../../../domain/entities/order/order_form_error.dart';
import '../../../domain/entities/order/place.dart';
import '../../../domain/entities/order/place_suggestion.dart';
import '../../../domain/entities/order/placed_order.dart';
import '../../../domain/entities/order/price_range.dart';
import '../../../domain/entities/order/route_quote.dart';
import 'order_status.dart';

/// État de la commande en cours de saisie (partagé par tous ses écrans).
final class OrderState extends Equatable {
  /// Crée un état.
  const OrderState({
    this.status = OrderStatus.editing,
    this.activeField = OrderField.dropoff,
    this.pickup,
    this.dropoff,
    this.suggestions = const [],
    this.isSearching = false,
    this.currentPlace,
    this.pickupIsCurrent = false,
    this.isLocating = false,
    this.mode = DeliveryMode.standard,
    this.needsInsulatedBag = false,
    this.recipientPhone = '',
    this.quote,
    this.range,
    this.price = 0,
    this.errors = const {},
    this.failure,
    this.placedOrder,
  });

  /// Phase courante.
  final OrderStatus status;

  /// Champ d'adresse en cours de saisie.
  final OrderField activeField;

  /// Lieu de retrait choisi.
  final Place? pickup;

  /// Lieu de livraison choisi.
  final Place? dropoff;

  /// Lieux proposés pour le champ actif.
  final List<PlaceSuggestion> suggestions;

  /// Vrai pendant une recherche de lieux.
  final bool isSearching;

  /// Position actuelle de l'utilisateur, si elle est connue.
  final Place? currentPlace;

  /// Vrai si le lieu de retrait est la position actuelle.
  final bool pickupIsCurrent;

  /// Vrai pendant la recherche de la position actuelle.
  final bool isLocating;

  /// Mode de livraison.
  final DeliveryMode mode;

  /// Vrai si un sac isotherme est requis.
  final bool needsInsulatedBag;

  /// Numéro du destinataire saisi.
  final String recipientPhone;

  /// Trajet estimé.
  final RouteQuote? quote;

  /// Prix recommandé et fourchette du mode courant.
  final PriceRange? range;

  /// Prix proposé, en FCFA.
  final int price;

  /// Erreurs de saisie, affichées après une tentative.
  final Set<OrderFormError> errors;

  /// Échec du dernier appel.
  final Failure? failure;

  /// Commande envoyée.
  final PlacedOrder? placedOrder;

  /// Un appel réseau est en cours.
  bool get isBusy =>
      status == OrderStatus.quoting || status == OrderStatus.placing;

  /// Copie ; [failure] retombe à `null` sauf s'il est fourni.
  OrderState copyWith({
    OrderStatus? status,
    OrderField? activeField,
    Place? pickup,
    bool clearPickup = false,
    Place? dropoff,
    bool clearDropoff = false,
    bool clearQuote = false,
    List<PlaceSuggestion>? suggestions,
    bool? isSearching,
    Place? currentPlace,
    bool? pickupIsCurrent,
    bool? isLocating,
    DeliveryMode? mode,
    bool? needsInsulatedBag,
    String? recipientPhone,
    RouteQuote? quote,
    PriceRange? range,
    int? price,
    Set<OrderFormError>? errors,
    Failure? failure,
    PlacedOrder? placedOrder,
  }) => OrderState(
    status: status ?? this.status,
    activeField: activeField ?? this.activeField,
    pickup: clearPickup ? null : pickup ?? this.pickup,
    dropoff: clearDropoff ? null : dropoff ?? this.dropoff,
    suggestions: suggestions ?? this.suggestions,
    isSearching: isSearching ?? this.isSearching,
    currentPlace: currentPlace ?? this.currentPlace,
    pickupIsCurrent: clearPickup
        ? false
        : pickupIsCurrent ?? this.pickupIsCurrent,
    isLocating: isLocating ?? this.isLocating,
    mode: mode ?? this.mode,
    needsInsulatedBag: needsInsulatedBag ?? this.needsInsulatedBag,
    recipientPhone: recipientPhone ?? this.recipientPhone,
    quote: clearQuote ? null : quote ?? this.quote,
    range: clearQuote ? null : range ?? this.range,
    price: clearQuote ? 0 : price ?? this.price,
    errors: errors ?? this.errors,
    failure: failure,
    placedOrder: placedOrder ?? this.placedOrder,
  );

  @override
  List<Object?> get props => [
    status,
    activeField,
    pickup,
    dropoff,
    suggestions,
    isSearching,
    currentPlace,
    pickupIsCurrent,
    isLocating,
    mode,
    needsInsulatedBag,
    recipientPhone,
    quote,
    range,
    price,
    errors,
    failure,
    placedOrder,
  ];
}
