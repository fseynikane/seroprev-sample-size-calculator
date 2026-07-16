# Revue requise des données du recensement

Statut : **non validé pour une allocation opérationnelle**.

- Source : `rapport-etat-structure-population-rgph5-rgph.pdf` (RGPH5, INSTAT-BCR, 2022).
- Tableau transcrit : Tableau A.21, page imprimée XLII (population du district de Bamako par âge quinquennal, sexe et total). La somme transcrite est 4 211 468 personnes des ménages ordinaires ; le profil général du PDF donne 4 227 569 pour la population du district, qui inclut des composantes différentes.
- Méthode : extraction texte `pdftotext`, transcription des lignes du tableau, vérification manuelle des chiffres et conservation des catégories d’âge originales.
- Données manquantes : le tableau A.21 n'est pas ventilé par commune. Les fichiers `bamako_population_study_age_groups.xlsx` et `data_example/bamako_population.xlsx` distinguent explicitement les valeurs officielles agrégées des valeurs estimées de planification.
- Groupes d’âge : le crosswalk agrège uniquement les catégories quinquennales ; aucune catégorie n'est divisée.
- Sites R01 : la source de référence est **`Dengue-Sero Arms - Study Sites Final .xlsx`**. Les sites du protocole sont historiques et ne doivent pas être utilisés comme liste finale.
- À approuver : concordance 4 211 468 vs 4 227 569, répartition communale à utiliser, et méthode éventuelle de dénominateur CSCom.

## Source géographique ajoutée

- `data_raw/rgph5_repertoire_localites_2023.pdf` : Répertoire des localités du Mali en 2023, INSTAT/BCR, élaboré à partir du RGPH5. Il fournit 19 régions, 159 cercles, 808 communes et 7 arrondissements de Bamako avec effectifs 2023.
- Fichier extrait : `data_processed/census_geography_population_2023.csv`.
- Source web officielle : https://instat-mali.org/laravel-filemanager/files/shares/rgph/repvila-rgph5_rgph.pdf
- Statut : extraction automatique à contrôler avant utilisation finale ; les effectifs géographiques sont disponibles, mais la ventilation par âge est encore estimée à partir de la structure d'âge de Bamako.

L'application construit désormais automatiquement les effectifs à partir de cette base intégrée, sans import obligatoire. Pour une commune ou un site, elle affiche un avertissement et marque les effectifs comme `estimated planning denominator` tant qu'un dénominateur officiel commune × âge n'a pas été ajouté et validé. Elle refuse de présenter ces estimations comme des données censitaires officielles.
