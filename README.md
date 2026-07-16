# Seroprev Sample Size Calculator

Application R Shiny bilingue (français/English) pour planifier une enquête de séroprévalence : taille d’échantillon, allocation par commune et tranche d’âge, scénarios de précision, puissance, pondérations et rapports Excel/Word/HTML.

English: A bilingual R Shiny application for seroprevalence survey planning: sample-size calculation, allocation by geography and age group, precision scenarios, power assessment, sampling weights, and Excel/Word/HTML reports.

## Description / Description

L’application utilise la base démographique intégrée du recensement malien 2023. L’utilisateur sélectionne le niveau géographique (site, commune, cercle, région ou Mali), les zones à cibler et les tranches d’âge. Aucun chargement de données n’est obligatoire pour l’analyse standard. Les sites finaux doivent être distingués des sites historiques du protocole.

English: The application uses the integrated 2023 Mali census geography and population database. The user selects a geographic level (site, commune, cercle, region, or Mali), target areas, and age groups. No data upload is required for the standard workflow. Final study sites must be kept separate from historical protocol sites.

## Fonctionnement / Workflow

1. Ouvrir l’onglet **Données / Data**, choisir le niveau géographique et sélectionner les zones.
2. Choisir les tranches d’âge.
3. Dans **Paramètres / Parameters**, choisir l’approche A (taille fixée) ou B (taille nécessaire), puis renseigner prévalence, marge d’erreur, confiance, DEFF et pertes.
4. Cliquer sur **Calculer / Calculate**.
5. Consulter séparément les résultats de précision et de puissance.
6. Dans **Exports**, cliquer sur Excel, Word ou HTML, puis choisir la langue dans la fenêtre proposée.

1. In **Data**, choose the geographic level and target areas.
2. Select the target age groups.
3. In **Parameters**, choose approach A (fixed sample size) or B (required sample size), then enter prevalence, margin of error, confidence, DEFF, and attrition.
4. Click **Calculate**.
5. Review precision and power results separately.
6. In **Exports**, click Excel, Word, or HTML, then select the report language.

## Méthodes statistiques / Statistical methods

Pour une proportion, la taille SRS de base est `n_SRS = z² p(1-p) / d²`. Avec correction pour population finie : `n_FPC = n_SRS / [1 + (n_SRS - 1)/N]`.

L’effet de plan de grappe utilisé est `DEFF = 1 + [(1 + CV²)m - 1] rho`, où `m` est la taille moyenne de grappe, `rho` l’ICC et `CV` le coefficient de variation. La taille recrutée est ensuite gonflée pour le DEFF et les pertes : `n_recruit = ceil(n / (1 - dropout))`.

Les allocations disponibles sont proportionnelle, minimum garanti, Neyman et allocation optimale avec coût. L’arrondi entier utilise la méthode de Hamilton. Les poids de base sont `w_h = N_h / n_h`; ils restent marqués théoriques jusqu’à l’intégration des effectifs observés.

The implemented methods include the Wilson confidence interval, finite-population correction, cluster design effect, attrition inflation, proportional allocation, minimum allocation, Neyman allocation, cost-adjusted allocation, Hamilton integer rounding, and design weights. Power is reported only when null and alternative prevalences (`p0`, `p1`) are supplied.

## Références scientifiques / Scientific references

- Cochran, W.G. (1977). *Sampling Techniques*, 3rd ed. Wiley. https://archive.org/details/samplingtechniqu0000coch
- Kish, L. (1965). *Survey Sampling*. Wiley. https://books.google.com/books?id=3xVHAQAAIAAJ
- Neyman, J. (1934). “On the Two Different Aspects of the Representative Method.” *Journal of the Royal Statistical Society*, 97(4), 558–625. https://doi.org/10.1111/j.2397-2335.1934.tb04184.x
- Wilson, E.B. (1927). “Probable Inference, the Law of Succession, and Statistical Inference.” *Journal of the American Statistical Association*, 22(158), 209–212. https://doi.org/10.1080/01621459.1927.10502953
- Kerry, S.M. & Bland, J.M. (2001). “Sample size in cluster randomisation.” *BMJ*, 322, 1159. https://pmc.ncbi.nlm.nih.gov/articles/PMC2665662/
- United Nations Statistics Division. *Handbook of Surveys on Individuals and Households*. https://unstats.un.org/UNSDWebsite/statcom/session_56/documents/BG-3p-Handbook_of_Surveys_on_Individuals_and_Households-E.pdf

Ces références justifient les formules générales ; le choix final des paramètres doit rester cohérent avec le protocole, le plan de sondage et l’analyse statistique prévue.

## Installation locale / Local installation

Prérequis : R >= 4.3 et RStudio (facultatif).

```r
install.packages(c("shiny","bslib","DT","readxl","openxlsx","dplyr","tidyr","ggplot2","scales","officer","flextable","testthat"))
shiny::runApp()
```

Pour vérifier l’installation : `Rscript tests/testthat.R`.

Requirements: R >= 4.3 and optionally RStudio. Install the packages listed above, open the project directory, and run `shiny::runApp()`.

## Serveur local / Local server deployment

```bash
R -e 'shiny::runApp(host="0.0.0.0", port=3838)'
```

Ouvrir ensuite `http://localhost:3838`. Sur un réseau local, remplacer `localhost` par l’adresse IP du serveur et autoriser le port 3838. Pour un usage partagé, placer l’application derrière un proxy HTTPS et ajouter une authentification.

English: Run the same command on the server, expose port 3838, and place the app behind an HTTPS reverse proxy and authentication for shared or sensitive use.

## Docker / Docker deployment

```bash
docker build -t seroprev-sample-size-calculator .
docker run --rm -p 3838:3838 seroprev-sample-size-calculator
```

Then open `http://localhost:3838`.

## Sources de population / Population sources

La base intégrée est construite à partir du *Répertoire des localités du Mali 2023 (RGPH5)* de l’INSTAT. Voir `CENSUS_DATA_REVIEW_REQUIRED.md` pour la traçabilité, les limites et la vérification requise avant utilisation opérationnelle. Les sites finaux proviennent du fichier d’étude final, et non du protocole historique.

The integrated database is based on the INSTAT *Répertoire des localités du Mali 2023 (RGPH5)*. See `CENSUS_DATA_REVIEW_REQUIRED.md` for provenance and required review before operational use.

## Auteur / Contact

UCRC Data Science Unit — Copyright 2026  
ucrcdatascience@icermali.org
