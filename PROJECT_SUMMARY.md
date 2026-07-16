# Résumé du projet

L'application `BamakoSeroSampleDesigner` est une interface Shiny modulaire pour la conception d'une enquête de séroprévalence stratifiée.

## Sources consultées

- Protocole R01 anglais/français et consentements : objectifs, cohortes Dengue-Aiguë et Dengue-Séro, suivi à 6/12/18/24 mois, DEFF de travail 2 et perte au suivi de 20 %.
- `rapport-etat-structure-population-rgph5-rgph.pdf` : Tableau A.21, page imprimée XLII, âge quinquennal du district de Bamako.
- `Dengue-Sero Arms - Study Sites Final .xlsx` : 12 sites finaux, 125 participants/site (référence prioritaire pour les sites).
- `repvila-rgph5_rgph.pdf` (INSTAT/BCR, 2023) : répertoire des localités avec 19 régions, 159 cercles, 808 communes et 7 arrondissements de Bamako et leurs populations 2023.

## Limites et décisions

Le PDF fournit un profil d'âge pour Bamako global, mais pas de dénominateur commune × âge ni CSCom × âge. Les fichiers dérivés sont donc étiquetés `official aggregate` ou `estimated planning frame`. Aucun fichier de données finales validées n'est créé sans approbation de la revue `CENSUS_DATA_REVIEW_REQUIRED.md`.

L'interface ne demande plus de charger une base de population pour l'analyse standard. Elle construit les effectifs depuis la base censitaire intégrée à partir des zones et tranches d'âge choisies par l'utilisateur. Pour les communes/sites, une estimation de planification à parts égales est utilisée uniquement lorsqu'aucun dénominateur officiel n'est disponible, avec avertissement visible.

## Fichiers créés

Voir `data_raw/`, `data_processed/`, `data_example/` et `inst/templates/`. Les exports de l'application comprennent Excel, Word, HTML, CSV et PNG.
