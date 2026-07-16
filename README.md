# Seroprev Sample Size Calculator

## Version française

### Description

**Seroprev Sample Size Calculator** est une application R Shiny développée par l’UCRC Data Science Unit pour planifier des enquêtes de séroprévalence. Elle calcule la taille d’échantillon, répartit l’échantillon par commune et tranche d’âge, sépare les évaluations de précision et de puissance, calcule les pondérations et produit des rapports Excel, Word et HTML.

La base démographique intégrée s’appuie sur le recensement malien 2023. L’utilisateur peut sélectionner un site, une commune, un cercle, une région ou l’ensemble du Mali, ainsi que les tranches d’âge ciblées. Aucun chargement de données n’est obligatoire pour l’analyse standard.

### Utilisation

1. Dans **Données**, choisir le niveau géographique et les zones ciblées.
2. Sélectionner les tranches d’âge.
3. Dans **Paramètres**, choisir l’approche A (taille fixée) ou B (taille nécessaire).
4. Renseigner la prévalence attendue, la marge d’erreur, la confiance, le DEFF et les pertes anticipées.
5. Cliquer sur **Calculer**.
6. Consulter séparément les résultats de précision et de puissance.
7. Dans **Exports**, choisir Excel, Word ou HTML, puis sélectionner la langue dans la fenêtre proposée.

### Méthodes statistiques

Pour une proportion, la taille SRS de base est : `n_SRS = z² p(1-p) / d²`.

Avec correction pour population finie : `n_FPC = n_SRS / [1 + (n_SRS - 1)/N]`.

L’effet de plan de grappe est : `DEFF = 1 + [(1 + CV²)m - 1] rho`, où `m` est la taille moyenne de grappe, `rho` l’ICC et `CV` le coefficient de variation. La taille recrutée est gonflée pour le DEFF et les pertes : `n_recruit = ceil(n / (1 - dropout))`.

Les allocations disponibles sont proportionnelle, minimum garanti, Neyman et optimale avec coût. L’arrondi entier utilise Hamilton. Les poids de base sont `w_h = N_h / n_h` et restent théoriques jusqu’à l’intégration des effectifs observés.

La puissance n’est calculée que lorsque `p0` et `p1` sont fournis.

### Références scientifiques

- Cochran, W.G. (1977). *Sampling Techniques*, 3rd ed. Wiley. https://archive.org/details/samplingtechniqu0000coch
- Kish, L. (1965). *Survey Sampling*. Wiley. https://books.google.com/books?id=3xVHAQAAIAAJ
- Neyman, J. (1934). “On the Two Different Aspects of the Representative Method.” https://doi.org/10.1111/j.2397-2335.1934.tb04184.x
- Wilson, E.B. (1927). “Probable Inference, the Law of Succession, and Statistical Inference.” https://doi.org/10.1080/01621459.1927.10502953
- Kerry, S.M. & Bland, J.M. (2001). “Sample size in cluster randomisation.” https://pmc.ncbi.nlm.nih.gov/articles/PMC2665662/
- United Nations Statistics Division. *Handbook of Surveys on Individuals and Households*. https://unstats.un.org/UNSDWebsite/statcom/session_56/documents/BG-3p-Handbook_of_Surveys_on_Individuals_and_Households-E.pdf

### Installation sur ordinateur

Prérequis : R >= 4.3 et RStudio facultatif.

```r
install.packages(c("shiny","bslib","DT","readxl","openxlsx","dplyr","tidyr","ggplot2","scales","officer","flextable","testthat"))
shiny::runApp()
```

Tests : `Rscript tests/testthat.R`.

### Déploiement sur serveur local

```bash
R -e 'shiny::runApp(host="0.0.0.0", port=3838)'
```

Ouvrir `http://localhost:3838`. Pour un usage partagé, utiliser un proxy HTTPS et une authentification.

### Déploiement Docker

```bash
docker build -t seroprev-sample-size-calculator .
docker run --rm -p 3838:3838 seroprev-sample-size-calculator
```

### Sources de population

La base intégrée est construite à partir du *Répertoire des localités du Mali 2023 (RGPH5)* de l’INSTAT. Voir `CENSUS_DATA_REVIEW_REQUIRED.md` pour la traçabilité. Les sites finaux doivent provenir du fichier d’étude final, et non du protocole historique.

### Auteur et contact

**Auteur : Dr Fousseyni KANE**  
fouskane@icermali.org · +223 74544044  
UCRC Data Science Unit — Copyright 2026 — ucrcdatascience@icermali.org

---

## English version

### Description

**Seroprev Sample Size Calculator** is an R Shiny application developed by the UCRC Data Science Unit for seroprevalence survey planning. It calculates sample sizes, allocates samples by commune and age group, separates precision and power assessments, calculates sampling weights, and generates Excel, Word, and HTML reports.

The integrated population database is based on the 2023 Mali census. Users can select a site, commune, cercle, region, or the whole country, together with target age groups. No data upload is required for the standard analysis.

### Workflow

1. In **Data**, select the geographic level and target areas.
2. Select the target age groups.
3. In **Parameters**, choose approach A (fixed sample size) or B (required sample size).
4. Enter expected prevalence, margin of error, confidence level, DEFF, and anticipated attrition.
5. Click **Calculate**.
6. Review precision and power results separately.
7. In **Exports**, choose Excel, Word, or HTML, then select the report language.

### Statistical methods

For a proportion, the base SRS size is `n_SRS = z² p(1-p) / d²`. With finite-population correction: `n_FPC = n_SRS / [1 + (n_SRS - 1)/N]`.

The cluster design effect is `DEFF = 1 + [(1 + CV²)m - 1] rho`, where `m` is the mean cluster size, `rho` is the ICC, and `CV` is the coefficient of variation. Recruitment size is inflated for design effect and attrition: `n_recruit = ceil(n / (1 - dropout))`.

Available allocations are proportional, minimum guaranteed, Neyman, and cost-adjusted optimal allocation. Integer rounding uses Hamilton’s method. Base weights are `w_h = N_h / n_h` and remain theoretical until observed counts are integrated.

Power is calculated only when `p0` and `p1` are supplied.

### Scientific references

The methods are supported by Cochran (sampling), Kish (survey sampling and design effects), Neyman (stratified allocation), Wilson (binomial proportion intervals), Kerry and Bland (cluster design effects), and the United Nations survey handbook. The full references and links are listed in the French section above.

### Local installation and deployment

Install R >= 4.3 and the packages listed in the French section, then run `shiny::runApp()`. For a local server use:

```bash
R -e 'shiny::runApp(host="0.0.0.0", port=3838)'
```

For Docker:

```bash
docker build -t seroprev-sample-size-calculator .
docker run --rm -p 3838:3838 seroprev-sample-size-calculator
```

Open `http://localhost:3838`. Use HTTPS and authentication for shared deployments.

### Author, population sources and contact

The integrated database is based on the INSTAT *Répertoire des localités du Mali 2023 (RGPH5)*. See `CENSUS_DATA_REVIEW_REQUIRED.md` for provenance and limitations. Final study sites must come from the final study-site file rather than the historical protocol.

**Author: Dr Fousseyni KANE**  
fouskane@icermali.org · +223 74544044  
UCRC Data Science Unit — Copyright 2026 — ucrcdatascience@icermali.org
