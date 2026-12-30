# Express : règles de l'application (version 1)

Ce fichier décrit toutes les règles métier d'Express. Les valeurs données sont des valeurs par défaut : celles marquées **[réglable]** se changent dans le back-office sans mise à jour de l'application. Celles marquées **[à valider]** sont des propositions à confirmer par l'équipe et par une enquête terrain à Abidjan.

Documents liés : [brainstorming du dispatch](BRAINSTORM-DISPATCH.md), [cahier des charges et roadmap](https://claude.ai/artifact/4ekyj1QUo5BLbP2LeqSYCc), [maquettes](https://claude.ai/artifact/ENuT4XW2FQDgg25LydosyB), [design system](https://claude.ai/artifact/3wW5hzGsBWKmz458Tf3BZ8).

---

## 1. Principes de la version 1

1. **Aucun paiement en ligne pour les courses.** Le client paie le livreur en espèces, à la livraison.
2. **Le livreur garde 100 % du cash des courses.**
3. **Express gagne grâce au crédit du livreur.** Pour recevoir des courses, le livreur recharge son crédit auprès d'Express, par appel ou dans l'application. À chaque course livrée, des frais sont déduits de ce crédit.
4. **Le prix se négocie.** Le serveur calcule un prix recommandé. Le client propose un prix dans une fourchette. Les livreurs acceptent ou contre-proposent.
5. **Un livreur peut avoir plusieurs courses à la fois**, dans une limite réglée par Express, avec un itinéraire calculé pour réduire le trajet.
6. **Le serveur décide, jamais l'application.** Prix, fourchettes, frais et crédit sont toujours recalculés et vérifiés côté serveur.

---

## 1 bis. Inscription et statuts de compte

### Client

1. Numéro de téléphone, puis code reçu par SMS (4 chiffres).
2. **Premier passage seulement** : le client renseigne son **nom de famille** et son **prénom**.
3. Il arrive sur l'accueil. Les connexions suivantes vont directement à l'accueil.

### Livreur (professionnel)

1. Numéro de téléphone, puis code reçu par SMS.
2. Étape 1, informations : nom de famille, prénom, zone de travail, véhicule (moto, tricycle, voiture).
3. Étape 2, documents obligatoires, chacun en photo : **pièce d'identité, permis de conduire, carte grise, assurance, photo de profil**.
4. Le dossier est envoyé. Le livreur arrive sur l'accueil, mais l'accueil affiche la page **« Documents en cours de validation »**. Cette page reste affichée **tant que le compte n'est pas validé** : le livreur ne reçoit aucune course et ne peut pas passer en ligne.
5. Quand un administrateur valide tous les documents, le livreur reçoit un SMS et l'accueil s'ouvre.
6. Si un document est refusé, le livreur voit lequel et pourquoi, et peut le renvoyer.

### Statuts

| Compte | Statut | Ce que voit l'utilisateur |
|---|---|---|
| Client | Actif | L'application normale |
| Client | Bloqué | Page « Votre compte est bloqué » : motif, numéro, e-mail et horaires du support |
| Livreur | En validation | Page « Documents en cours de validation », avec l'état de chaque document |
| Livreur | Actif | L'application normale |
| Livreur | Bloqué ou suspendu | Page « Votre compte est bloqué » : motif et numéro de contact |

### Règles du back-office

- Un livreur ne peut être activé que si **chaque document a été ouvert et validé** par un administrateur ayant la permission « Valider les livreurs et leurs documents ».
- Le dossier affiche l'identité du livreur, sa zone, son véhicule, la date de réception, et une vignette par document avec son statut (à vérifier, validé, refusé). Un clic ouvre le document en grand.
- Le dossier montre aussi son crédit et ses mouvements, sa note, ses courses et ses gains des 30 derniers jours. Les courses demandent en plus la permission « Voir les commandes ».
- La fiche d'un client montre son numéro, sa note donnée par les livreurs, ses dépenses des 30 derniers jours et ses courses. Elle s'ouvre avec la permission « Bloquer un client » **[à valider]**.
- Bloquer un client ou un livreur demande un **motif obligatoire** (documents expirés, comportement, fraude suspectée, non-paiement, autre). Ce motif est affiché à l'utilisateur sur la page de blocage.
- Tout blocage, déblocage, validation et refus est inscrit dans le journal d'audit.
- Une assurance ou un permis expiré bloque automatiquement le livreur jusqu'à mise à jour du document.

---

## 2. Comment Express gagne de l'argent

### 2.1 Qui paie quoi à qui

| Étape | Qui paie | À qui | Comment | Exemple |
|---|---|---|---|---|
| Recharge | Le livreur | Express | Mobile Money, par appel ou dans l'application | 5 000 F |
| Course | Le client | Le livreur | Espèces, à la livraison | 1 350 F |
| Frais | Le crédit du livreur | Express | Déduit automatiquement à la livraison | 162 F (12 %) |

Express ne touche jamais l'argent des courses. Il est payé d'avance, via les recharges, et ne risque donc aucun impayé sur ses frais.

### 2.2 Ce que gagne le livreur avec une recharge

Hypothèses : prix moyen 1 350 F, frais 12 %, soit 162 F par course.

| Recharge | Bonus offert | Crédit | Courses possibles | Cash encaissé | Reste au livreur |
|---|---|---|---|---|---|
| 3 000 F | 0 F | 3 000 F | 18 | 24 300 F | 21 300 F |
| 5 000 F | 0 F | 5 000 F | 30 | 40 500 F | 35 500 F |
| 10 000 F | 1 000 F | 11 000 F | 67 | 90 450 F | 80 450 F |

- **Courses possibles** = crédit ÷ frais par course, arrondi vers le bas.
- **Cash encaissé** = courses × prix moyen.
- **Reste au livreur** = cash encaissé − recharge payée. C'est avant l'essence et l'entretien de la moto.
- Le livreur paie donc environ 12 % de ce qu'il encaisse. Plus le prix moyen est haut, plus une recharge rapporte en cash, mais moins elle dure en nombre de courses.

### 2.3 Ce que gagne Express

```
Revenu Express = courses livrées × prix moyen × taux de frais
```

Exemple : 10 000 courses livrées par mois × 1 350 F × 12 % = **1 620 000 F par mois**. C'est une hypothèse de calcul, pas une prévision.

Le bonus de recharge est un coût marketing : Express encaisse 10 000 F mais crédite 11 000 F.

---

## 3. Le crédit du livreur

| Règle | Valeur par défaut |
|---|---|
| Frais par course | 12 % du prix final **[réglable]**. Le montant est figé quand le client choisit le livreur |
| Crédit minimum pour recevoir des courses | 500 F **[réglable]** |
| Bonus de recharge | 10 % dès 10 000 F rechargés **[réglable]** |
| Moment de la déduction | À la livraison confirmée par le livreur, position GPS vérifiée (section 10) |
| Course annulée | Aucun frais pour le moment, quel que soit le moment et la personne qui annule |
| Crédit insuffisant | Le livreur passe hors ligne et est invité à recharger |
| Remboursement du crédit non utilisé | Non défini **[à valider]** |
| Durée de validité du crédit | Illimitée **[à valider]** |

### 3.1 Comment se fait une recharge

Le livreur a deux moyens. Dans les deux cas, il reçoit un SMS et une notification, le bonus s'applique, et l'opération apparaît dans l'historique et le journal d'audit.

**Par appel, avec son code livreur**

1. Le livreur fait un dépôt Mobile Money sur un numéro d'Express affiché dans l'application (`RECHARGE_DEPOSIT_NUMBERS`).
2. Il appelle Express (`SUPPORT_PHONE`) et donne son **code livreur** (ex. KY-4408), le montant et la **référence du dépôt**.
3. L'agent vérifie que le dépôt est arrivé, puis saisit le tout dans le back-office (vue « Recharges »). Le crédit est ajouté tout de suite.

Un même dépôt n'est crédité qu'une fois. Si la recharge est annulée (section 3.2), sa référence peut être ressaisie.

**Dans l'application**

1. Le livreur choisit un montant, de 500 F à 500 000 F **[à valider]**, et un opérateur : Wave, Orange, MTN, Moov ou Djamo.
2. Il paie sur la page ouverte par **Jeko**.
3. Le crédit n'est ajouté qu'après la confirmation signée de Jeko, ou après vérification auprès de Jeko si cette confirmation se perd. Il n'est ajouté qu'une fois.

- Les frais de Jeko sont à la charge d'Express : 5 000 F payés donnent 5 000 F de crédit **[à valider]**.
- Un compte bloqué ou pas encore validé ne peut pas payer dans l'application.
- Pour les essais, un **simulateur** remplace Jeko (`PAYMENT_DRIVER=simulator`). Il est refusé en production.

Seuls les rôles qui ont la permission « Enregistrer une recharge livreur » peuvent saisir une recharge.

### 3.2 Recharge saisie par erreur

- Seul un administrateur peut annuler une recharge, y compris payée dans l'application, avec un **motif obligatoire** inscrit au journal.
- Toute la recharge est annulée, bonus compris, par un mouvement inverse. La recharge d'origine reste visible. Le bon montant se saisit ensuite comme une nouvelle recharge.
- Annuler une recharge payée dans l'application retire le crédit mais **ne rembourse pas** l'argent : le remboursement se fait à part.
- Une recharge ne s'annule qu'une fois. Le livreur est prévenu par SMS.
- Le crédit peut devenir **négatif** si le livreur en a déjà utilisé une partie. Sous le crédit minimum, il passe hors ligne **[à valider]**.

---

## 4. Calcul du prix recommandé

Le prix est calculé par le serveur pour chaque demande, au moment où le client choisit sa destination.

### 4.1 Formule

```
trajet         = prix_de_base + distance_km × prix_km + durée_min × prix_minute

base_course    = max( prix_minimum,
                      trajet × coefficient_zone × coefficient_véhicule )

hausse         = min( hausse_maximale,
                      Σ ( poids_i × facteur_i ) )

prix           = max( prix_minimum,
                      arrondi( base_course × (1 + hausse) × coefficient_mode, pas_de_prix ) )

fourchette     = de max( prix_minimum, seuil_bas × prix )  arrondi au pas supérieur
                 à  seuil_haut × prix                      arrondi au pas inférieur
```

- **Le prix minimum est un plancher absolu** : ni un mode moins cher ni la négociation ne peuvent descendre en dessous.
- La durée est celle du trajet **avec le trafic du moment**. Les bouchons sont donc déjà facturés à la minute.
- Le coefficient de zone est celui de la commune de **retrait**, trouvée par le serveur à partir de la position. Hors des communes connues, il vaut × 1,00.
- Le serveur calcule tous les modes en une fois et enregistre un **devis** valable 10 minutes **[réglable]**, avec les paramètres utilisés.

### 4.2 Paramètres de base **[réglables]**

| Paramètre | Défaut |
|---|---|
| Prix de base | 500 F |
| Prix au km | 100 F |
| Prix à la minute | 10 F |
| Prix minimum d'une course | 700 F |
| Pas de prix (arrondi) | 50 F |
| Hausse maximale | + 60 % |

### 4.3 Facteurs dynamiques **[réglables]**

Chaque facteur a une valeur `f` entre 0 et 1 et un poids `w` (la hausse maximale qu'il peut ajouter). Un poids de 0 désactive le facteur.

| Facteur | Poids par défaut | Valeur du facteur `f` |
|---|---|---|
| Demande sur offre | 30 % | `clamp((demandes ÷ livreurs en ligne − 1) ÷ 2, 0, 1)` : 0 si demandes ≤ livreurs, 1 si demandes ≥ 3 × livreurs ou si aucun livreur n'est en ligne. Toujours 0 sous 5 demandes **[réglable]** |
| Météo | 20 % | 0 temps sec, 0,5 pluie, 1 forte pluie |
| Heure de pointe | 15 % | 1 dans les plages configurées (ex. 7h à 9h et 17h à 19h), sinon 0 |
| Nuit | 20 % | 1 dans la plage configurée (ex. 21h à 5h), sinon 0 |
| Trafic | 0 % (désactivé, déjà compté dans la durée) | De 0 (fluide) à 1 (bouchons), calculé avec le temps de trajet réel par rapport au temps sans trafic |
| Zone | Multiplicateur par commune | × 1,00 partout au lancement. Ex. Plateau × 1,05, Yopougon × 0,95 **[à valider]** |
| Véhicule | Multiplicateur par véhicule | × 1,00 partout au lancement **[à valider]** |

Au lancement, seuls l'heure de pointe et la nuit s'appliquent. La météo attend un fournisseur, et la demande attend les courses et la position des livreurs.

La demande et l'offre se mesurent par zone, sur les 10 dernières minutes : nombre de demandes en attente et nombre de livreurs en ligne et libres dans la zone.

### 4.4 Exemple

Trajet de 8,4 km, 22 minutes, pluie, demande forte (2 demandes pour 1 livreur), heure de pointe.

- Base du trajet : 500 + 8,4 × 100 + 22 × 10 = **1 560 F**
- Demande : 30 % × 0,5 = 15 %
- Météo : 20 % × 0,5 = 10 %
- Pointe : 15 % × 1 = 15 %
- Total des hausses : **+ 40 %** (sous le plafond de 60 %)
- Prix : 1 560 × 1,40 = 2 184 F, arrondi à **2 200 F**
- Fourchette de négociation : 1 550 F à 3 300 F (70 % et 150 %, arrondis à 50 F)

### 4.5 Règles de sécurité sur le prix

- Le prix recommandé est figé pendant toute la négociation d'une demande.
- Le client voit le prix recommandé, jamais le détail des facteurs.
- Chaque modification d'un paramètre de prix est inscrite dans le journal d'audit (qui, quand, ancienne et nouvelle valeur).
- Un simulateur dans le back-office montre l'effet d'un changement avant l'enregistrement.

---

### 4.6 Modes de livraison **[réglables]**

Le client choisit un mode avant de voir le prix. Un mode plus rapide coûte plus cher. Les modes se renomment, s'activent et se règlent dans le back-office (Tarifs). Créer un quatrième mode demande encore une modification du code.

| Mode | Délai annoncé | Coefficient de prix | Regroupement avec d'autres courses | Diffusion de l'offre |
|---|---|---|---|---|
| Urgent | environ 30 minutes | × 1,30 | Non | Immédiate, aux livreurs les plus proches |
| Standard | environ 1 heure | × 1,00 | Oui, détour de 10 minutes au plus | Par vagues |
| Économique | jusqu'à 2 heures | × 0,80 | Oui, détour de 20 minutes au plus | Par vagues |

Pour chaque mode, l'administrateur règle : le nom, le délai annoncé, le coefficient de prix (en %), si le regroupement est autorisé, et si le mode est actif.

Exemple avec le trajet de la section 4.4 (1 560 F de base, + 40 % de hausses) :

- Standard : 1 560 × 1,40 = 2 184 F, soit **2 200 F**
- Urgent : 1 560 × 1,40 × 1,30 = 2 839 F, soit **2 850 F**
- Économique : 1 560 × 1,40 × 0,80 = 1 747 F, soit **1 750 F**

Un mode plus lent qui n'est pas moins cher est masqué. C'est le cas d'Économique sur les courses au prix minimum.

La fourchette de négociation (70 % à 150 %) s'applique au prix du mode choisi, sans descendre sous le prix minimum. Le livreur voit le mode et l'heure limite de livraison avant d'accepter. Comme les frais Express sont un pourcentage du prix, une course urgente rapporte plus au livreur et à Express.

---

## 5. Négociation du prix

| Règle | Défaut |
|---|---|
| Seuil bas | 70 % du prix recommandé **[réglable]**, jamais sous le prix minimum |
| Seuil haut | 150 % du prix recommandé **[réglable]** |
| Pas d'ajustement | 50 F **[réglable]** |
| Durée d'une offre | 90 secondes **[réglable]** |
| Contre-offres par livreur et par course | 3 **[réglable]** |
| Délai de choix du client après la fin de l'offre | 60 secondes, s'il a reçu au moins une réponse **[réglable]** **[à valider]** |
| Rayon de diffusion initial | 2 km, élargi de 1 km par vague jusqu'à 5 km **[réglable]** |
| Vagues de diffusion | 5 livreurs les plus proches, puis les suivants toutes les 20 secondes **[réglable]**. En mode urgent, tous ceux du rayon d'un coup |

Déroulement :

1. Le client choisit sa destination, voit le prix recommandé et l'ajuste dans la fourchette.
2. L'application indique ses chances d'acceptation (élevées au-dessus du prix recommandé, faibles en dessous de 85 %).
3. Le serveur diffuse l'offre aux livreurs éligibles du rayon.
4. Chaque livreur accepte, contre-propose (dans la même fourchette) ou ignore, sans pénalité.
5. Le client voit les réponses avec le prix, le délai d'arrivée, la note, le nombre de courses et le véhicule, puis choisit.
6. Le prix choisi devient le prix final. Il ne change plus.

Précisions :

- Accepter le prix du client n'est pas compté comme une contre-offre. Une nouvelle contre-offre remplace la précédente.
- La diffusion s'arrête tant qu'une réponse attend le client, et reprend si elle est retirée.
- Un livreur choisi sur une course est retiré des autres négociations.
- Les numéros de téléphone et le nom du destinataire ne sont donnés au livreur qu'une fois choisi.
- Après expiration, le client peut relancer avec un autre prix tant que son devis est valable.

Le serveur refuse toute offre ou contre-offre hors fourchette, quelle que soit la requête envoyée par l'application.

---

## 6. Appariement : qui reçoit une demande

Un livreur reçoit une demande seulement si **tout** est vrai :

- il est en ligne et son compte est actif (documents validés, non suspendu) ;
- sa position date de moins de 2 minutes **[réglable]** ;
- son crédit est supérieur ou égal au crédit minimum ;
- il est dans le rayon de diffusion ;
- il n'a pas atteint le nombre maximum de courses simultanées (**une seule** tant que les courses groupées de la section 7 ne sont pas construites) ;
- son véhicule est celui demandé par le client ;
- il a déclaré un sac isotherme, si le client a coché « Cette livraison nécessite un sac isotherme ». Il le déclare quand il passe en ligne **[à valider]**.

Les demandes sont affichées au livreur triées par distance puis par prix. Il voit : trajet, distance jusqu'au retrait, prix proposé, écart avec le prix recommandé.

---

## 7. Courses groupées (plusieurs courses à la fois)

| Règle | Défaut |
|---|---|
| Courses simultanées maximum | 2 **[réglable]**, 3 plus tard |
| Détour maximum pour une course supplémentaire | 10 minutes **[réglable]** |
| Détour maximum en pourcentage du temps de la première course | 30 % **[réglable]** |
| Retard maximum pour un client déjà en cours | 10 minutes **[réglable]** |

Express propose une course supplémentaire à un livreur déjà en course si :

- le retrait est proche de son trajet actuel ;
- le détour respecte les limites ci-dessus ;
- aucun client déjà en cours n'est retardé au-delà de la limite ;
- le maximum de courses simultanées n'est pas atteint.

Le livreur voit avant d'accepter : le détour (kilomètres et minutes en plus), le prix de la nouvelle course et son gain. Il peut refuser sans pénalité.

Une course en mode urgent n'est pas regroupée par défaut. Chaque course garde son propre prix négocié, sa propre preuve de livraison et ses propres frais. Le livreur encaisse chaque course séparément en espèces.

---

## 8. Itinéraire optimisé

Chaque course contient deux arrêts : un **retrait** et une **livraison**. Pour un livreur avec plusieurs courses, le serveur calcule l'ordre des arrêts le plus court en temps de trajet. C'est un problème de collecte et livraison avec contraintes.

### 8.1 Contraintes

- Le retrait d'une course passe toujours avant sa livraison.
- Aucun client ne dépasse sa limite de retard.
- Le nombre de colis portés en même temps respecte la capacité du véhicule **[à valider]**.

### 8.2 Algorithme (heuristique en 3 temps)

```
fonction calculer_itinéraire(arrêts_restants, position_livreur):
    # 1. Insertion la moins coûteuse
    ordre = []
    pour chaque course non placée:
        pour chaque position i < j possible dans ordre:
            insérer retrait en i et livraison en j
            garder la meilleure position (temps total minimal)
                respectant les contraintes
        placer la course à cette position

    # 2. Amélioration locale (2-opt)
    répéter tant que le temps total baisse:
        pour chaque paire d'arrêts (a, b):
            inverser le segment entre a et b
            si les contraintes sont respectées et le temps baisse:
                garder le nouvel ordre

    # 3. Vérification
    si un client dépasse sa limite de retard:
        refuser la course supplémentaire (ou conserver l'ordre précédent)

    retourner ordre
```

Le coût de chaque trajet entre deux arrêts vient d'une matrice de durées de la carte (Google Maps, Mapbox ou OpenStreetMap, à choisir), avec le trafic du moment.

### 8.3 Quand l'itinéraire est recalculé

- à l'acceptation d'une nouvelle course ;
- après chaque arrêt terminé ;
- quand le trafic change fortement (écart de plus de 20 % sur le temps restant) ;
- à la demande du livreur (bouton « Recalculer »).

### 8.4 Sans réseau

L'application garde le dernier itinéraire reçu. Si les durées ne peuvent pas être mises à jour, les distances sont estimées à vol d'oiseau multipliées par 1,3.

### 8.5 Exemple illustratif

Course A : Riviera 2 vers Plateau. Course B : Cocody Danga vers Plateau.

| Ordre | Arrêt | Kilomètres cumulés |
|---|---|---|
| 1 | Retrait A, Riviera 2 | 0 km |
| 2 | Retrait B, Cocody Danga | 3,2 km |
| 3 | Livraison B, Plateau | 10,3 km |
| 4 | Livraison A, avenue Chardy | 10,9 km |

A puis B l'une après l'autre : environ 22,6 km. Ordre optimisé : 10,9 km, soit environ moitié moins, avec deux courses payées.

---

## 9. Cycle de vie d'une course

| Statut | Signification |
|---|---|
| Demandée | Le client a proposé un prix, l'offre est diffusée |
| En négociation | Des livreurs ont répondu ou contre-proposé |
| Acceptée | Le client a choisi un livreur, le prix est figé |
| En route vers le retrait | Le livreur se déplace |
| Colis récupéré | Le livreur confirme le retrait (photo possible) |
| En livraison | Le livreur se déplace vers la destination |
| Livrée | La preuve de livraison est validée, les frais sont déduits du crédit |
| Annulée | Par le client, le livreur ou l'expiration de l'offre |
| En litige | Un litige est ouvert, traité par le support |

Chaque changement de statut est horodaté et conservé.

### 9.1 Annulations

- **Client avant l'acceptation** : libre, sans conséquence.
- **Client après l'acceptation** : libre en version 1, avec un motif obligatoire. Les annulations répétées baissent sa fiabilité **[à valider]**.
- **Livreur après l'acceptation** : motif obligatoire. Les annulations répétées entraînent un avertissement puis une suspension temporaire **[à valider]**.
- **Aucune offre acceptée** avant la fin de la durée : l'offre expire, le client peut relancer ou augmenter son prix.

---

## 10. Remise du colis et espèces

Aucun code n'est demandé au destinataire par défaut. Le livreur prouve la remise :

1. Il est à moins de 150 m de la destination **[réglable]**.
2. Il confirme la livraison. **Aucune photo n'est demandée.** Le destinataire a reçu un SMS avec un lien de suivi au départ du livreur ; il en reçoit un second à la livraison et peut répondre « Reçu » ou « Problème ». Le lien expire 7 jours après la fin de la course.
3. Le livreur encaisse le prix négocié en espèces auprès du destinataire (ou du client).

Un **code de remise** à 4 chiffres reste disponible comme option, activable dans le back-office pour les colis de valeur **[réglable]**.

Garde-fous : le livreur ne reçoit aucune nouvelle course tant que la précédente n'est pas confirmée ; la livraison se confirme automatiquement si le livreur reste 5 minutes à moins de 150 m de la destination **[à valider, pas encore construit]**. Un compte bloqué en pleine course peut la terminer, mais pas en commencer une autre.

Express ne manipule pas l'argent des courses. En cas de désaccord (cash non remis, colis non reçu, supplément demandé), un **litige** est ouvert depuis la course et traité par le support. Il peut être ouvert par le client, le livreur ou le destinataire, jusqu'à 72 heures après la livraison **[réglable]** **[à valider]**.

Le support voit les numéros du client, du livreur et du destinataire dans le dossier de la commande **[à valider]**. Sa décision est visible par le client et le livreur, et la course revient à « Livrée ».

Voir [BRAINSTORM-DISPATCH.md](BRAINSTORM-DISPATCH.md) pour la réflexion sur ce choix.

---

## 10 bis. Notation, sécurité, sanctions

- Notation mutuelle de 1 à 5 après chaque course, une seule fois et sans modification possible **[à valider]**. Le client voit la note moyenne des livreurs ; la note des clients est enregistrée mais pas encore montrée. Le client peut ajouter un pourboire en espèces (non géré par l'application).
- Les livreurs sont vérifiés avant activation : pièce d'identité, permis, carte grise, assurance. Un administrateur valide chaque document.
- Une assurance expirée suspend automatiquement le livreur jusqu'à mise à jour.
- Détection de fraude : annulations répétées, comptes multiples, position GPS falsifiée, supplément demandé hors application.
- Bouton d'urgence et partage de trajet disponibles pendant la course.

---

## 11. Paramètres réglables dans le back-office

| Clé | Défaut | Où |
|---|---|---|
| `base_fare` | 500 F | Tarification |
| `per_km` | 100 F | Tarification |
| `per_min` | 10 F | Tarification |
| `min_fare` | 700 F | Tarification |
| `rounding_step` | 50 F | Tarification |
| `surge_cap` | 60 % | Tarification |
| `weight_demand` | 30 % | Tarification |
| `weight_weather` | 20 % | Tarification |
| `weight_rush` | 15 % | Tarification |
| `weight_night` | 20 % | Tarification |
| `weight_traffic` | 0 % | Tarification |
| `demand_min_requests` | 5 | Tarification |
| `rush_morning_start`, `rush_morning_end` | 7 h, 9 h | Tarification |
| `rush_evening_start`, `rush_evening_end` | 17 h, 19 h | Tarification |
| `night_start`, `night_end` | 21 h, 5 h | Tarification |
| `zone.<commune>.price_pct` | 100 % | Tarification |
| `vehicle.<véhicule>.price_pct` | 100 % | Tarification |
| `quote_ttl_min` | 10 min | Tarification |
| `fallback_speed_kmh` | 23 km/h | Tarification |
| `low_pct` | 70 % | Tarification |
| `high_pct` | 150 % | Tarification |
| `offer_duration_s` | 90 s | Tarification |
| `max_counters` | 3 | Tarification |
| `max_active_orders` | 1 | Négociation (commandes en cours par client) |
| `radius_km` | 2 km | Tarification |
| `radius_step_km`, `radius_max_km` | 1 km, 5 km | Tarification |
| `wave_size`, `wave_interval_s` | 5, 20 s | Tarification |
| `choice_duration_s` | 60 s | Tarification |
| `location_ttl_s` | 120 s | Tarification |
| `fee_pct` | 12 % | Tarification |
| `min_credit` | 500 F | Tarification |
| `bonus_pct` | 10 % | Tarification |
| `bonus_threshold` | 10 000 F | Tarification |
| `mode.<nom>.label` | Urgent / Standard / Économique | Tarification, modes de livraison |
| `mode.<nom>.minutes` | 30 / 60 / 120 | Tarification, modes de livraison |
| `mode.<nom>.price_pct` | 130 / 100 / 80 | Tarification, modes de livraison |
| `mode.<nom>.batch` | non / oui / oui | Tarification, modes de livraison |
| `mode.<nom>.active` | oui | Tarification, modes de livraison |
| `max_batch` | 2 | Tarification |
| `max_detour_min` | 10 min | Tarification |
| `max_detour_pct` | 30 % | Tarification |
| `max_client_delay_min` | 10 min | Tarification |
| `proof_code` | non | Tarification |
| `geofence_m` | 150 m | Tarification |
| `dispute_window_h` | 72 h | Tarification |
| `staff_session_min` | 30 min | Sécurité |

Le back-office n'affiche pas les réglages des courses groupées (`max_batch`, `max_detour_*`, `max_client_delay_min`, `mode.<nom>.batch`) : ils n'ont aucun effet tant que le regroupement n'est pas construit. Chaque paramètre a une limite basse et une limite haute, dans `backend/app/Support/SettingsCatalog.php` **[à valider]**.

---

## 12. Rôles et permissions

| Permission | Administrateur | Opérations | Support | Finance |
|---|---|---|---|---|
| Voir les commandes | oui | oui | oui | oui |
| Traiter les litiges **[à valider]** | oui | oui | oui | non |
| Modifier les prix et seuils | oui | oui | non | non |
| Valider les livreurs et leurs documents | oui | oui | non | non |
| Enregistrer une recharge livreur | oui | oui | non | oui |
| Annuler une recharge | oui | non | non | non |
| Bloquer un client | oui | oui | oui | non |
| Exporter les données | oui | non | non | oui |
| Gérer l'équipe et les rôles | oui | non | non | non |
| Accéder à la sécurité et au journal | oui | non | non | non |

Le rôle Administrateur garde toutes les permissions et ne peut pas être modifié. La double authentification est obligatoire pour toute l'équipe. Les sessions expirent après 30 minutes d'inactivité **[réglable]**.

Précisions de la version 1 **[à valider]** :

- La double authentification utilise une application (Google Authenticator ou équivalent), sans SMS.
- Les permissions des trois autres rôles sont modifiables, sauf « Annuler une recharge », « Gérer l'équipe et les rôles » et « Accéder à la sécurité et au journal », réservées à l'administrateur.
- Bloquer ou débloquer un livreur demande la permission « Valider les livreurs et leurs documents ».
- Quatre exports CSV : commandes, mouvements de crédit, livreurs, clients. Les deux derniers contiennent les numéros de téléphone. Une période d'un an au plus.
- Un administrateur ne peut pas modifier ses propres droits ni désactiver son compte.

---

## 13. Journal d'audit

Sont enregistrés, avec l'heure, le membre et l'adresse IP : connexions et échecs de connexion, changements de prix et de paramètres, ouvertures, validations et refus de documents, activations et suspensions de livreurs, recharges de crédit et leurs annulations, blocages de clients, exports de données, changements de rôles et de permissions.

---

## 14. Questions ouvertes

1. Le crédit non utilisé est-il remboursable ? Pendant combien de temps est-il valable ?
2. Faudra-t-il plus tard des frais en cas d'annulation après le retrait du colis ? Aucun pour le moment.
3. Taux de frais final : 12 % est une hypothèse. Une enquête auprès de 30 à 50 livreurs doit le confirmer.
4. Capacité par type de véhicule (moto, tricycle) pour les courses groupées.
5. Source des données de météo et de trafic (carte, service météo) et leur coût.
6. Statut juridique du crédit prépayé : à faire valider par un juriste local.
7. Qui vérifie les dépôts Mobile Money et répond aux appels de recharge, et à quels horaires ?
