# Brainstorming : comment dispatcher les courses (inspiré de Yango)

Objectif : décider comment Express attribue les courses aux livreurs, s'il faut ramasser tous les colis avant de livrer, et comment prouver la livraison sans demander de code au destinataire.

## 1. Ce qu'on sait de Yango, et ce qu'on ne sait pas

Yango ne publie pas le fonctionnement interne de son dispatch côté application grand public. Voici ce qui est documenté, avec la source.

| Sujet | Ce qui est documenté | Source |
|---|---|---|
| Attribution des repas (Yango Deli, Abidjan) | Le livreur est affecté automatiquement : l'algorithme cherche le plus proche du restaurant | [Abidjan.net](https://news.abidjan.net/articles/716941/restauration-le-service-yango-deli-desormais-disponible-a-abidjan) |
| Livraison de colis (Abidjan) | Porte-à-porte, prix minimum de 650 F avec 2 km inclus | [Abidjan.net](https://news.abidjan.net/articles/684686/le-service-8239livraison8239-de-lapplication-yango-est-arrive-a-abidjan) |
| Regroupement (produit B2B Yango Tech) | Un algorithme d'apprentissage automatique regroupe les commandes d'une même zone et les confie à un seul livreur | [Yango Tech](https://retail.yango-tech.com/products/courier-application) |
| Courses à plusieurs arrêts (Yandex Pro, livreurs en voiture) | Le livreur est payé pour chaque colis livré. L'application suggère l'itinéraire optimal. Un destinataire peut être ajouté en cours de route. Toute commande acceptée doit être terminée. À l'enlèvement, une commande non prête peut être annulée sans toucher aux autres | [Yandex Pro](https://pro.yandex.com/am-en/knowledge-base/delivery/couriers/multizakazy) |
| Regroupement dans l'outil de routage Yandex | Options « groupe contigu » (aucune autre commande servie entre les membres), « groupe ordonné », « tout ou rien », fusion des commandes à la même adresse | [Yandex Routing](https://yandex.ru/routing/doc/vrp/concepts/grouping-locations.html?lang=en) |
| Dispatch Yandex Taxi (article tiers, 2019) | L'apprentissage automatique élargit le choix aux chauffeurs encore en course mais qui se dirigent vers la zone, et peut chercher un chauffeur avant que le client valide si la demande est attendue forte | [Medium](https://medium.com/@underthehood21/machine-learning-for-the-win-7fad19f0e358) |

**Ce que je n'ai pas trouvé :**

1. **Ramassage complet avant livraison ?** Aucune source ne fixe une règle. Dans l'exemple de Yandex Pro, un seul point de retrait sert plusieurs destinataires : le livreur prend tout au même endroit, puis livre. Quand les expéditeurs sont différents, l'application suggère simplement « l'itinéraire optimal ». On peut en déduire que l'ordre est calculé, pas imposé.
2. **Code demandé au destinataire ?** Vous indiquez que Yango n'en demande pas. Je n'ai trouvé aucune source qui confirme ou infirme ce point pour Abidjan. La seule vérification de remise citée par Yandex Pro est le numéro inscrit sur l'emballage pour les commandes de magasins et de restaurants.

À confirmer sur le terrain : faire une commande Yango à Abidjan, observer ce que voit le livreur et le destinataire, et interviewer 5 livreurs Yango.

## 2. Les quatre façons d'empiler des courses

| Mode | Principe | Exemple | Complexité |
|---|---|---|---|
| A. Même retrait | Plusieurs colis du même expéditeur, ramassés ensemble puis livrés | Une boutique envoie 3 colis | Faible |
| B. Sur le trajet | Une 2e course dont le retrait est proche du trajet actuel | Retrait à Danga pendant un trajet Riviera vers Plateau | Moyenne |
| C. Chaînage | On propose la course suivante avant la fin de la livraison en cours, quand la destination est proche du prochain retrait | Livraison à Plateau, retrait suivant à Plateau | Moyenne |
| D. Aucune | Une course à la fois | Colis urgent ou volumineux | Aucune |

Recommandation version 1 : modes A et B, avec un maximum de 2 courses, puis C ensuite. Le mode C est celui qui réduit le plus le temps à vide : le livreur est déjà dans la bonne zone quand il finit.

## 3. Ramasser tout puis livrer, ou alterner ?

| Stratégie | Avantage | Inconvénient |
|---|---|---|
| **Tout ramasser, puis tout livrer** | Simple à expliquer au livreur et au client, peu d'erreurs | Le premier client attend longtemps si les retraits sont éloignés |
| **Alterner retraits et livraisons** | Trajet le plus court, clients servis plus vite | Plus de colis différents à gérer, plus d'erreurs possibles, ordre moins intuitif |

Règle proposée pour Express :

- Même point de retrait : on ramasse tout, puis on livre (mode A).
- Retraits différents : le serveur calcule l'ordre le plus court en respectant deux règles : le retrait d'une course passe toujours avant sa livraison, et aucun client n'est retardé de plus de 10 minutes (voir [REGLES.md](REGLES.md), sections 7 et 8).
- Le livreur voit toujours une liste d'arrêts numérotés, jamais un calcul caché. Il peut refuser une course supplémentaire sans pénalité.
- Une course acceptée doit être menée à bout. Exception reprise de Yandex : si un colis n'est pas prêt au retrait, le livreur l'annule seul, sans toucher à l'autre course.

## 4. Pistes pour le dispatch d'Express

Express n'attribue pas directement : il diffuse l'offre du client à plusieurs livreurs, qui acceptent ou contre-proposent. Le dispatch décide donc **qui reçoit l'offre et dans quel ordre**.

1. **Éligibilité** : en ligne, documents valides, crédit suffisant, dans le rayon, capacité libre.
2. **Classement des livreurs** par score, par exemple : temps d'arrivée estimé (poids fort), note, taux d'acceptation, ancienneté, équité (un livreur qui n'a rien reçu depuis longtemps monte).
3. **Diffusion par vagues** : les 5 meilleurs reçoivent l'offre, puis les suivants après 20 secondes si personne n'a répondu, pour éviter de spammer tout le monde.
4. **Chaînage** : un livreur sur le point de finir (moins de 3 minutes, destination proche du retrait) est ajouté à la liste. C'est l'idée la plus intéressante tirée de Yandex Taxi.
5. **Anticipation** : en heure de pointe ou sous la pluie, ouvrir la recherche dès que le client choisit sa destination, avant qu'il ne propose son prix.
6. **Équité** : limiter le nombre d'offres reçues par minute et par livreur, pour ne pas favoriser toujours les mêmes.

## 5. Pas de code pour le destinataire : comment prouver la livraison ?

Un code oblige le destinataire à être joignable et à comprendre le processus. Sans code, la preuve repose sur d'autres éléments.

| Preuve | Rôle | Défaut possible |
|---|---|---|
| Photo du colis remis (**écartée**, décision du 16 décembre 2026) | Preuve visuelle pour les litiges | Peut être prise sans remettre vraiment, ralentit le livreur |
| Position GPS du livreur à 150 m maximum de la destination | Empêche de confirmer à distance | Imprécise en ville dense |
| SMS au destinataire avec lien de suivi et bouton « Reçu » / « Problème » | Le destinataire confirme sans code à retenir | Tous n'ont pas de smartphone |
| Confirmation du client dans l'application | Preuve de l'expéditeur | Le client peut oublier |
| Code de remise, en option | Utile pour les colis de valeur | Frein pour les autres |

Décision pour la version 1 : **aucun code par défaut et aucune photo**. Le livreur confirme la livraison à moins de 150 m de la destination. Le destinataire reçoit un SMS de suivi. Le code reste un réglage activable dans le back-office (Tarification, « Preuve de livraison »).

## 6. Risques liés à l'absence de code

- **Livraison confirmée sans livraison** : contrôle de la position, réponse « Reçu » ou « Problème » du destinataire, signalement du client. Sans photo, il n'y a plus de preuve visuelle en cas de litige.
- **Livreur qui retarde sa confirmation pour éviter les frais** : les frais sont déduits à la confirmation, et le livreur ne reçoit aucune nouvelle course tant que la précédente n'est pas confirmée ; confirmation automatique si le livreur reste 5 minutes à moins de 150 m de la destination.
- **Cash non remis par le destinataire** : litige ouvert depuis la course, traité par le support.

## 7. Ce qu'il faudrait mesurer

| Indicateur | Pourquoi |
|---|---|
| Part des courses groupées | Mesure si le regroupement est utilisé |
| Détour moyen accepté (minutes) | Règle le détour maximum |
| Retard moyen du premier client sur une course groupée | Vérifie qu'on ne dégrade pas le service |
| Taux d'acceptation des courses supplémentaires | Dit si les propositions sont pertinentes |
| Temps à vide entre deux courses | Mesure le gain du chaînage |
| Litiges pour livraison non reçue, avec et sans code | Valide le choix « sans code » |

Test conseillé : lancer à Cocody avec 20 livreurs, mode A et B seulement, et comparer le temps moyen et les litiges avec un groupe sans regroupement.

## 8. Décisions à prendre

1. Confirmer sur le terrain ce que fait réellement Yango (code, ordre de ramassage).
2. Valider sur le terrain « sans code et sans photo », avec le seul contrôle de position.
3. Fixer le maximum de courses simultanées (2 au lancement) et le détour maximum (10 minutes).
4. Décider si le chaînage (mode C) entre dans la version 1 ou 1.5.
5. Choisir la carte qui fournit les durées de trajet et le trafic.
