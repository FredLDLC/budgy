# Changelog Budgy

Suivi de version de l'outil. Pour revenir à une version donnée : `git checkout vX.Y.Z`.

## v1.22.0
- Travail à plusieurs : chaque enregistrement ne modifie que ce qui a été changé, plus aucune page ne peut écraser le travail des autres
- Les saisies des collègues apparaissent toutes seules (toutes les 10 secondes), y compris dans la fenêtre d'édition ouverte
- La base conserve les versions précédentes des opérations pendant 180 jours
- Base de données : voir `supabase/partage.sql` (retour arrière : `supabase/retour-arriere-partage.sql`, avec la v1.21.4)

## v1.21.4
- « Prix d'achat HT (€) » : le € s'affiche aussi pour les opérations en euros

## v1.21.3
- Titres « Prix promo TTC (€) » et « Total HT » avec la devise de l'opération
- La colonne « Désignation » reste lisible ; fenêtre d'édition plus large pour les opérations en devise

## v1.21.2
- La devise est indiquée dans les titres « Budget HT » et « Budget TTC » ; colonnes élargies (« Ventes » réduite)

## v1.21.1
- L'ID partenaire (et l'ID LDLC) ne sont plus obligatoires pour enregistrer une opération
- Le taux de conversion s'affiche à droite du bouton « Live »

## v1.21.0
- Programmation back-office : si des promos existent aux mêmes dates, choix « Remplacer et programmer » ou « Annuler » (la promo existante est modifiée, rien n'est supprimé)
- Aperçu intégré de la page produit remplacé par un lien sur chaque référence ; demande à Claude raccourcie (plus de collage manuel pour les grosses opérations)

## v1.20.1
- Programmation back-office : la case Materiel.net est désormais cochée (auparavant le site était ignoré)

## v1.20.0
- Bouton unique « Chercher codes AR + prix d'achat » : catalogue Webby, puis LDLC.com pour les réf LDLC absentes du catalogue (une seule demande à Claude)
- « Importer des données » devient « Charger plusieurs lignes »
- Colonne « Marge » (taux de marque) ; la modifier recalcule le prix promo TTC
- Alerte avant programmation si une marge est de 5 % ou moins

## v1.19.0
- Sécurité : la base vérifie elle-même l'identité ; sans compte approuvé, rien n'est lisible ni modifiable (scripts dans `supabase/`)
- Connexion par e-mail (ou ADMIN) avec le mot de passe habituel ; une reconnexion est nécessaire une fois
- Bandeau d'alerte si un enregistrement échoue
- Attention : revenir à une version antérieure demande aussi d'exécuter `supabase/retour-arriere.sql`

## v1.18.0
- Fenêtre d'édition : nouvelle colonne « Prix d'achat HT », à gauche de « Budget HT » (absente du rapport PDF)
- Nouveau bouton « 💶 Prix d'achat » : Claude lit la colonne HA du catalogue Webby (par la réf LDLC, sinon la réf partenaire) pour les produits sans prix d'achat

## v1.17.0
- « Chercher les AR » : les références contenant « / » (Apple, écrans Philips…) sont enfin trouvées
- « Chercher les AR » : seuls les produits neufs sont retenus (état lu sur la fiche) ; à plusieurs résultats, on garde celui qui a exactement la référence ; en cas de doute ou sans résultat, la référence est exclue et listée dans le rapport
- Bouton 🌍 : même correction pour les références contenant « / »
- « Programmer » : la demande envoyée à Claude indique que la création est déjà confirmée

## v1.16.5
- « Chercher les AR » et « Programmer » : si Claude ne s'ouvre pas (application Windows absente), un message l'explique au lieu de ne rien faire ; les instructions sont toujours copiées dans le presse-papiers

## v1.16.4
- Correction : « Chercher les AR » et « Programmer » indiquaient à tort que l'extension Claude in Chrome n'était pas installée (fichiers renommés par l'extension 1.0.124). Si la détection échoue, on peut désormais cliquer sur « Continuer » ; le choix est mémorisé dans le navigateur

## v1.16.3
- Import des données : meilleure reconnaissance automatique de la colonne « Prix promo TTC » (« Promo » seul, accents et espaces insécables, priorité au prix promo sur le prix public) ; une colonne « Prix de vente » n'est plus prise pour les ventes

## v1.16.2
- Corbeilles de suppression d'opération (liste et fenêtre d'édition) : icône rouge seule, sans fond ni bordure
- Page principale : version de Budgy et date du dernier push affichées en petit tout en bas (ex. « Budgy v1.16.2 (21/12/2026 14:39) »)
- Sous-titre « Gestion des budgets promotionnels » au lieu de « Suivi des budgets promotionnels » (connexion, page principale, export PDF)

## v1.16.1
- Liste des produits : colonne 🌍 à droite de la désignation, qui ouvre l'article sur LDLC.com dans un nouvel onglet (recherche par Ref LDLC si renseignée, sinon par Ref partenaire ; sinon message « Une référence partenaire ou LDLC est requise »)

## v1.16.0
- Nouveau bouton « 🔎 Chercher les AR » (entre « Importer des données » et « Copier les refs LDLC ») : Claude cherche sur LDLC.com chaque Ref partenaire des produits sans Ref LDLC et relève l'AR seulement si le résultat est unique (les versions « Occasion » / reconditionnées du même produit ne comptent pas ; un résultat unique issu d'une recherche approchante doit avoir la même réf constructeur ou le même EAN). Sinon, rien n'est renseigné. Suivi en direct dans l'onglet LDLC.com, puis retour automatique dans Budgy qui remplit les Ref LDLC (sans écraser celles déjà saisies)
- Corbeille de suppression de l'opération déplacée en haut, à gauche de la croix, dans un rouge plus doux sans contour (comme la suppression des lignes produits)

## v1.15.3
- Popup « L'extension Claude in Chrome n'est pas installée » : un seul bouton OK
- Détection de l'extension plus durable : une fois l'extension vue dans un navigateur, Budgy le mémorise, pour qu'une mise à jour de l'extension (qui renomme ses fichiers) ne déclenche pas le message à tort

## v1.15.2
- Programmer dans le backoffice : Budgy vérifie que l'extension Claude in Chrome est installée. Si oui, Claude s'ouvre directement avec la demande, sans message intermédiaire. Sinon : « L'extension Claude in Chrome n'est pas installée » (avec « Continuer quand même », au cas où une mise à jour de l'extension fausserait la détection)
- Programmation visible en direct dans l'onglet gestionweb : tableau des produits avec le statut de chaque ligne (contrôle, création, créée, erreur), liste des promos du produit affichée après chaque création, résumé final pendant 5 s avant le retour automatique dans Budgy. Claude laisse l'onglet au premier plan

## v1.15.1
- Compte-rendu du script back-office : noms des enseignes (LDLC.com, LDLC.pro, Rue du Commerce, TopAchat) au lieu des identifiants, et mention du prix barré pour chaque promo créée
- Édition d'opération : corbeille rouge en bas à droite pour supprimer l'opération, avec confirmation (bouton de confirmation rouge). Visible pour l'auteur de l'opération et les admins
- Bouton « 🏷️ Activer/désactiver les prix barrés » (nouvel emoji)

## v1.15.0
- Édition d'opération : boutons « Annuler » et « Sauvegarder les données » supprimés. Sauvegarde automatique 1,5 s après chaque modification (dès que l'opération est complète), et à la fermeture : croix, clic en dehors, Échap, fermeture de l'onglet ou du navigateur. Si l'opération est incomplète, Budgy propose de continuer la saisie ou de quitter sans enregistrer
- Colonne « Prix barré » par produit (case cochée par défaut), à droite du prix promo TTC, et bouton « ☑️ Activer/désactiver les prix barrés » aligné à droite sous le tableau. Le script back-office applique le prix barré produit par produit
- Fenêtre « Programmer dans le backoffice » supprimée : le bouton « 🖥️ Programmer dans le backoffice (Claude) » contrôle les produits (confirmation si certains seront ignorés), enregistre et ouvre Claude directement
- Bouton Programmer en bleu tant que l'opération n'a jamais été programmée, grisé ensuite avec « Programmé le jj/mm/aaaa » dans le bouton ; bouton « Exporter le rapport » à sa droite, avec son statut dans le bouton (« Disponible à partir du… », « Prêt à être exporté », « Généré le… »)
- La demande à Claude commence par le titre de l'opération (ex. « Opération Nedis test ») et demande de l'utiliser comme titre de conversation

## v1.14.4
- Programmation back-office plus rapide : Claude n'a plus que 2 actions (ouvrir un onglet, exécuter le script)
- Point de départ : une page gestionweb quasi vide (produit_promo.asp?panorama=1, ~65 ms) au lieu de la fiche produit complète
- Le script ouvre lui-même Budgy dans l'onglet à la fin ; Claude n'attend plus Budgy et ne vérifie plus le bandeau
- Étape de test : Claude montre la ligne créée au lieu d'une capture ; compte-rendu final raccourci
- La version du script est renvoyée dans le champ « script » (le champ « version » était masqué par l'outil de Claude)

## v1.14.3
- Exécuter vérifie d'abord que l'onglet Budgy est à jour : si une version plus récente est en ligne, un message demande de recharger la page (évite de lancer un ancien script)
- Le script renvoie sa version, que Claude indique dans son compte-rendu
- Constante BUDGY_VERSION à mettre à jour à chaque version

## v1.14.2
- Programmation back-office : la vérification après création repère la nouvelle promo en comparant la liste avec celle relevée avant (date de création comprise), au lieu d'exiger une correspondance parfaite. Relecture jusqu'à 8 fois, à 2 s d'intervalle
- Si la promo créée diffère de la demande (dates, prix, enseignes), elle compte comme créée avec le statut « créée (écart) » et le détail ; le traitement s'arrête là et l'opération passe quand même en « programmé »
- Claude doit recopier les commentaires du script mot pour mot dans son compte-rendu

## v1.14.1
- Programmation back-office : vérification après création plus fiable. Le script ne compte plus les lignes de la liste ; il cherche la promo exacte (dates, prix, enseignes) et relit la liste jusqu'à 6 fois, à 1,5 s d'intervalle. En cas d'échec, le compte-rendu indique ce qui a été lu en tête de liste

## v1.14.0
- Programmation back-office : Claude n'interprète plus une procédure pas à pas. Budgy génère un script prêt à l'emploi que Claude exécute en un seul appel dans un onglet gestionweb : création des promos par la même requête que le formulaire « Ajouter une promotion », puis vérification dans la liste
- Contrôle préalable de toutes les lignes avant toute création : réf inconnue, financement > 50 % du prix promo TTC (bloqué par le back-office), promo existante qui chevauche la période sur au moins une des enseignes. Au moindre problème, rien n'est créé et le processus est interrompu
- Pendant la création, arrêt à la première erreur (les promos déjà créées sont listées)
- Statut « programmé » automatique : si au moins une promo est créée, Claude ouvre Budgy (adresse #programme-<id>), qui enregistre la date. Si un onglet Budgy est déjà ouvert, c'est lui qui enregistre (pas d'écrasement), fenêtre d'édition comprise
- Bouton « ✅ Marquer comme programmé » supprimé ; le bouton « ▶️ Exécuter » prend sa place (en bas à droite). Exécuter enregistre d'abord l'opération
- Mention « Programmé dans le backoffice le jj/mm/aaaa » en rouge (fenêtre de programmation et en-tête de l'opération)
- Option « Confirmer chaque produit » supprimée (incompatible avec le script). « Tester sur le premier produit » reste cochée par défaut pendant la phase de mise au point
- Avertissement si l'opération inclut Materiel.net (pas de case dans le formulaire back-office)
- Liste des produits : colonne « Prix promo TTC » déplacée entre « Budget TTC » et « Ventes »

## v1.13.0
- Fenêtre "Programmer dans le backoffice" : les enseignes et la période ne sont plus répétées (déjà saisies dans l'opération)
- Le bouton "Copier les instructions pour Claude" devient "▶️ Exécuter" : il ouvre l'application Claude Desktop sur une nouvelle conversation avec la demande déjà remplie (lien claude://). Au-delà d'environ 13 500 caractères, les instructions passent par le presse-papiers
- Lien "Copier le texte" conservé en secours ; lignes de la demande plus compactes

## v1.12.0
- Édition d'opération : le bouton "Créer l'opération" / "Enregistrer" devient "✔️ Sauvegarder les données"
- Nouveau bouton "🚀 Programmer dans le backoffice" : ouvre une fenêtre qui récapitule enseignes, période et case "Prix barré", contrôle chaque produit (Ref LDLC au format AR + 12 chiffres, prix promo TTC) et copie les instructions à coller dans Claude (extension Claude in Chrome) pour créer les promos dans Gestion prix du back-office
- Bouton "✅ Marquer comme programmé" : enregistre la date (champ `backofficeDate`) et affiche "Programmé dans le backoffice — fait le jj/mm/aaaa"
- Liste des produits : nouvelle colonne "Prix promo TTC" (champ `prixPromo`), aussi prise en charge par "Importer des données"
- Nouveau champ d'opération `prixBarre` (par défaut coché)

## v1.11.2
- Édition d'opération, section Enseignes : la case "tout cocher" est renommée "Groupe LDLC" (au lieu de "Tous les statuts")

## v1.11.1
- Édition d'opération : boutons renommés "📥 Importer des données" et "✏️ Ajouter une ligne"

## v1.11.0
- Édition d'opération : bouton "Copier les refs LDLC" à droite de "Coller des données", copie dans le presse-papiers toutes les refs LDLC de l'opération séparées par une virgule

## v1.10.0
- Colonne "Période" : pour les opérations au statut "Déclaré" (À faire payer), ajout en rouge du nombre de jours écoulés depuis la fin de la promo, ex. "(il y a 4 jours)" ; en gras au-delà de 30 jours

## v1.9.0
- KPI "Déclaré" renommé en "À faire payer"
- KPI "Traité" renommé en "Traitées" (accord féminin pluriel, opérations)

## v1.8.0
- Le mode sombre/clair est mémorisé (localStorage) et restauré à la prochaine visite ; par défaut (première visite), le mode clair est chargé

## v1.7.1
- Fix : une règle CSS générique (`thead tr`) écrasait avec !important le fond blanc appliqué à l'en-tête du tableau principal en mode clair ; elle est corrigée pour renvoyer un fond blanc

## v1.7.0
- Mode clair : ligne d'en-tête du tableau principal (Marque, Fournisseur, Enseignes…) en fond blanc
- Mode clair : champ de recherche/filtre en fond blanc
- Édition d'opération : suppression du séparateur horizontal entre les lignes de la liste des produits

## v1.6.1
- Fix : les filtres rapides actifs en mode clair passent bien en fond noir + texte blanc (le noir pur entrait en collision avec une règle de conversion globale du mode clair qui le repassait en gris)
- Fix : la colorisation par statut des lignes du tableau principal (rouge = déclaré, vert = traité, etc.) ne fonctionnait plus en mode clair, à cause de la même collision (bordure de ligne en 0.06 qui écrasait le fond coloré) — la bordure de ligne est désormais calculée directement selon le mode

## v1.6.0
- Mode clair : carte "Liste des produits" (édition d'opération) en fond blanc
- Mode clair : filtres rapides (statut, période, acheteur) inactifs en blanc, actif en noir

## v1.5.0
- Bordure des KPI inactifs légèrement moins opaque (mode clair et sombre)
- À la connexion, filtrage par défaut sur les opérations de l'acheteur connecté, avec sélection automatique du statut selon la priorité : À déclarer > Déclaré > En cours > À venir > Traité (si aucune des précédentes n'a d'opération)

## v1.4.0
- Bordures des KPI (actives et inactives) passées à 2px pour mieux marquer la différence
- Nouveau filtre rapide de période "Plus de 30 jours" (opérations terminées depuis plus de 30 jours)

## v1.3.3
- Fix (vraie cause du décalage) : la barre de défilement verticale apparaissait/disparaissait selon le nombre de lignes du tableau filtré, ce qui redistribuait la largeur de toute la page (KPI compris). La place de la scrollbar est désormais toujours réservée (`scrollbar-gutter: stable`), donc plus aucun décalage horizontal au clic sur un filtre.

## v1.3.2
- Fix : le marquage d'un KPI actif se fait désormais via une ombre interne (box-shadow) au lieu de changer la bordure, pour garantir que la taille des cartes KPI reste parfaitement fixe quel que soit l'ordre de clic

## v1.3.1
- Cadre du logo LDLC réduit à 1px
- Bordure des KPI actifs réduite à 1px (au lieu de 3px) pour éviter le décalage de layout par rapport aux KPI inactifs

## v1.3.0
- Cadre blanc (2px solid) autour du logo Groupe LDLC en haut à gauche
- Retrait du "✓" après "Traité" dans le badge Statut
- KPI actif (filtre cliqué) : bordure pleine et foncée tout autour de la carte (mode sombre et clair) ; suppression du marquage supérieur par défaut sur les KPI non actifs

## v1.2.2
- Taille des emojis KPI augmentée de 5px supplémentaires (40px)

## v1.2.1
- Emoji "Déclaré" remplacé par 🫰🏻
- Marge libellé/donnée des KPI réduite de 3px
- Taille des emojis KPI augmentée de 3px

## v1.2.0
- Libellés des KPI en blanc (mode sombre)
- Nouveaux emojis KPI (✅, 🫰, 📩, ▶️, ⏭️), placés à gauche de la carte sur toute sa hauteur (plus gros)

## v1.1.0
- Suppression de l'encart d'avertissement "opération(s) à déclarer" (redondant avec le KPI "À déclarer")
- Mode sombre : fond des KPI plus coloré (moins terne)
- Ajout d'un emoji devant chaque KPI (✅ Traité, 💸 Déclaré, 📝 À déclarer, 🔄 En cours, 📅 À venir)

## v1.0.0
- Suppression du doublon d'affichage du numéro de document partenaire dans la colonne "Statut"
- Ajout d'une ligne de filtres rapides par acheteur sur l'écran principal
