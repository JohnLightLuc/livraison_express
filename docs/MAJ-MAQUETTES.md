# Brief : mise à jour des maquettes Express

Ce document s'adresse à l'agent qui modifiera les artefacts. Il se suffit à lui-même.

## 1. Contexte

Express est une application de livraison en Côte d'Ivoire avec prix négociable (type inDrive) et paiement en espèces. Les textes de l'interface sont en français.

| Artefact | Lien | Travail |
|---|---|---|
| Maquettes (app client, app livreur, back-office) | https://claude.ai/artifact/ENuT4XW2FQDgg25LydosyB | **À modifier** |
| Cahier des charges et roadmap | https://claude.ai/artifact/4ekyj1QUo5BLbP2LeqSYCc | Cohérence à vérifier |
| Design system | https://claude.ai/artifact/3wW5hzGsBWKmz458Tf3BZ8 | Cohérence à vérifier |

Dans le dossier du projet, `REGLES.md` et `BRAINSTORM-DISPATCH.md` sont **déjà à jour** sur la photo et le sac isotherme.

**Accès.** Il faut être connecté au compte Claude propriétaire des artefacts. Le compte `lamagniguitoure@gmail.com` reçoit « not found » sur les trois. Si c'est aussi votre cas, arrêtez-vous et prévenez l'utilisateur : ne créez pas de copie sans son accord.

**Ce que l'auteur de ce brief a vu.** Seulement deux captures de l'app client : « Qu'envoyez-vous ? » et l'écran du prix. L'écran du destinataire, l'app livreur et le back-office n'ont pas été vus : repérez-les dans l'artefact avant de les modifier.

## 2. Consignes générales

- Modifier l'artefact existant, pour garder le même lien. Les maquettes sont un canvas de type « Design » : l'index est `project/canvas.json` et chaque planche est un fichier `.dc.html` sous `project/`.
- Lire la version en ligne juste avant de publier, et n'envoyer que les fichiers modifiés.
- Réutiliser les couleurs, polices, rayons et icônes déjà présents. Ne pas introduire de nouveau style.
- Ne rien changer en dehors de ce brief.

## 3. App client

### 3.1 Écran « Qu'envoyez-vous ? »

État actuel : modes de livraison en 3 cartes empilées, puis sections « Type » (Colis, Document, Repas) et « Taille », puis bouton « Voir le prix ».

1. **Supprimer** entièrement les sections **Type** et **Taille**, ainsi que leurs données et leur logique. Retirer aussi leurs rappels sur les autres écrans (récapitulatif, suivi, historique, offre vue par le livreur), s'il y en a.
2. **Mettre les modes de livraison à l'horizontale** : 3 cartes côte à côte, de même largeur, toutes visibles sans défilement. Dans chaque carte, de haut en bas : illustration existante, nom, délai, écart de prix.

   | Carte | Délai | Prix |
   |---|---|---|
   | Urgent | 30 min | + 30 % |
   | Standard (sélectionné par défaut) | 1 h | Prix normal |
   | Économique | 2 h max | − 20 % |

   Garder le style de sélection actuel (fond vert clair, bordure vert foncé). « Économique » doit tenir sur une ligne.
3. **Ajouter sous les modes une option personnalisée**, sur toute la largeur :
   - Texte : « Cette livraison nécessite un sac isotherme »
   - Texte d'aide suggéré : « Repas, boissons, produits frais »
   - Contrôle rond de type radio, dessiné dans le style de l'app et non celui du navigateur.
   - Décochée par défaut. Un appui sur toute la carte coche, un second décoche.
   - Cochée : même style de sélection que les cartes de mode.
   - Accessibilité : `role="checkbox"` et `aria-checked`, car l'option est indépendante et peut être décochée.

### 3.2 Destinataire

- Demander **uniquement le numéro de téléphone**. Supprimer le champ du nom.
- Le bouton de validation ne dépend plus que du numéro.
- Partout où le nom du destinataire s'affichait (récapitulatif, suivi, app livreur, back-office), afficher son numéro.
- Ne pas toucher au nom et au prénom demandés au **client** à son inscription.

### 3.3 Écran du prix

État actuel : un bloc « PRIX RECOMMANDÉ · STANDARD » non cliquable, puis « Votre prix » avec les boutons − et +, puis « Proposer 1 350 FCFA ».

1. **Rendre ce bloc cliquable** pour changer de mode de livraison sans revenir en arrière. Ajouter un indice visuel, par exemple un chevron.
2. Comportement suggéré : l'appui ouvre un panneau bas « Mode de livraison » avec les 3 modes, leur délai et leur prix. Choisir un mode ferme le panneau.
3. Au changement de mode, mettre à jour :
   - le nom du mode et le prix recommandé ;
   - la fourchette « Vous pouvez proposer de … à … » ;
   - « Votre prix », remis au prix recommandé du nouveau mode ;
   - le message sur les chances d'acceptation et le montant du bouton « Proposer ».
4. Le mode reste synchronisé avec l'écran « Qu'envoyez-vous ? », dans les deux sens.

Valeurs pour le trajet de la maquette (8,4 km, 22 min), à partir du prix standard affiché de 1 350 F. Coefficients × 1,30, × 1,00 et × 0,80 ; fourchette de 70 % à 150 % ; arrondi aux 50 F les plus proches :

| Mode | Prix recommandé | Minimum | Maximum |
|---|---|---|---|
| Urgent | 1 750 F | 1 250 F | 2 650 F |
| Standard | 1 350 F | 950 F | 2 050 F |
| Économique | 1 100 F | 750 F | 1 650 F |

## 4. App livreur

1. **Supprimer la demande de photo à la livraison** : écran ou étape, bouton d'appareil photo, aperçu, textes et conditions de validation.
2. Nouveau déroulement : arrivée à moins de 150 m de la destination, **confirmation de la livraison**, encaissement des espèces. Aucun code n'est demandé par défaut.
3. Si un code de remise existe en option, le conserver.
4. **Ne pas supprimer** les photos de documents à l'inscription, ni la photo éventuelle au **retrait** du colis.
5. Si une demande nécessite un sac isotherme, afficher la mention « Sac isotherme requis » sur l'offre, avant acceptation.

## 5. Back-office

- Retirer le réglage de photo à la livraison (`proof_photo`) dans Tarification, « Preuve de livraison ». Garder le code de remise et la distance de 150 m.
- Retirer la photo de livraison, le type et la taille du détail d'une commande, s'ils y figurent.
- Afficher « Sac isotherme : oui / non » dans le détail d'une commande.

## 6. Cahier des charges et design system

- **Cahier des charges** : corriger les passages qui mentionnent la photo à la livraison, le type ou la taille du colis, ou le nom du destinataire. Ajouter le sac isotherme et le changement de mode sur l'écran du prix.
- **Design system** : ajouter la carte de mode horizontale et l'option personnalisée (états normal et coché), si les composants y sont documentés.

## 7. Points non tranchés : ne pas décider seul

1. **Déclaration du sac par le livreur.** Suggestion : une case « J'ai un sac isotherme » à l'étape 1 de l'inscription. Non validée par l'utilisateur.
2. **Colis volumineux.** Sans la taille, rien n'empêche de proposer un gros colis à une moto. Suggestion : une note libre du client. Non validée.

## 8. Vérification avant de rendre

- [ ] Type et Taille ont disparu, sans espace vide ni donnée orpheline.
- [ ] Les 3 modes tiennent côte à côte, sans texte coupé.
- [ ] L'option isotherme se coche et se décoche.
- [ ] Seul le numéro du destinataire est demandé, et le parcours se termine sans nom.
- [ ] Changer de mode sur l'écran du prix met à jour les valeurs du tableau 3.3.
- [ ] Le livreur termine une livraison sans photo.
- [ ] Le parcours complet, client puis livreur, fonctionne sans erreur.
- [ ] Les liens des artefacts n'ont pas changé.

À la fin, indiquer à l'utilisateur les écrans modifiés, ce qui n'a pas pu l'être, et rappeler les deux points de la section 7.
