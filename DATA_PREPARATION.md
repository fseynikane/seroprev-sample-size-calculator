# Préparer les données d'entrée

## Utilisation sans importation

Pour l'utilisation standard, aucune donnée n'est à charger. Dans l'application, saisir les communes/sites ciblés séparés par `;`, sélectionner les tranches d'âge et le niveau géographique. La population est alors construite depuis la base censitaire intégrée.

Le recensement fourni ne contient pas de dénominateur officiel commune × âge. Pour une commune, l'application affiche donc un avertissement et utilise uniquement une estimation de planification transparente. Cette estimation doit être remplacée par une table officielle lorsqu'elle sera disponible.

## Format recommandé : matrice

Les tranches d'âge sont en lignes et les zones ciblées en colonnes :

| age_group | Commune I | Commune II | Site A |
|---|---:|---:|---:|
| 1-9 | 120000 | 130000 | 25000 |
| 10-19 | 110000 | 115000 | 22000 |
| 20-39 | 180000 | 190000 | 35000 |
| 40-59 | 90000 | 95000 | 18000 |
| 60-69 | 25000 | 27000 | 5000 |
| 70-79 | 12000 | 14000 | 2500 |
| 80+ | 5000 | 6000 | 1000 |

La première colonne doit s'appeler `age_group`. Chaque autre colonne représente un site, une commune, un cercle, une région ou le Mali. Les populations doivent être numériques, positives et sans cellule vide.

## Fichier de sites facultatif

Si les sites à cibler doivent être sélectionnés séparément, fournir un fichier CSV/XLSX avec au moins une colonne parmi : `commune`, `site`, `CSCom`, `name`. Les noms doivent correspondre exactement aux noms des colonnes de la matrice. Les sites fournis par l'utilisateur remplacent toute liste par défaut.

Pour documenter la hiérarchie, utiliser aussi :

| level | site | parent | selected_for_study |
|---|---|---|---|
| region | Bamako | Mali | TRUE |
| commune | Commune II | Bamako | TRUE |
| site | CSCom exemple | Commune II | TRUE |

## Format long accepté

Le logiciel accepte également :

| level | commune | age_group | population |
|---|---|---|---:|
| commune | Commune II | 1-9 | 130000 |
| commune | Commune II | 10-19 | 115000 |

## Niveaux géographiques

Dans l'application, sélectionner le niveau analysé : site/CSCom, commune, cercle, région ou pays. Ne jamais mélanger des populations de niveaux différents dans un même calcul. Si les données d'âge sont disponibles uniquement pour le Mali ou pour Bamako global, les répartitions à un niveau plus fin doivent être marquées comme estimées et validées séparément.

## Contrôles avant import

1. vérifier les noms des zones et leur orthographe ;
2. vérifier que les totaux par âge correspondent au dénominateur officiel ;
3. vérifier qu'une population ne correspond pas à des ménages alors qu'une autre correspond aux individus ;
4. conserver la source, l'année, le tableau et la page dans un fichier de métadonnées ;
5. ne pas utiliser une estimation commune × âge comme donnée officielle sans approbation.
