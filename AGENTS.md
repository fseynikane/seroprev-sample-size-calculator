# Règles de maintenance

- Préserver la séparation entre **Precision-based assessment** et **Power-based assessment**.
- Ne jamais annoncer une puissance sans `p0` et `p1`.
- Ne pas modifier une formule statistique sans ajouter ou mettre à jour un test.
- Garantir les totaux d'allocation et la traçabilité des arrondis Hamilton.
- Ne jamais inventer une population démographique ; marquer toute estimation.
- Le protocole R01 sert de contexte. La liste finale des sites vient de `Dengue-Sero Arms - Study Sites Final .xlsx`.
- Exécuter `Rscript tests/testthat.R` avant chaque changement statistique.
- Conserver les références de source (PDF, tableau, page, classeur) dans les fichiers produits.
