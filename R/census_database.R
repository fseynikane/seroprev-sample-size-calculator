# Built-in census layer. The PDF provides official national and Bamako totals
# plus Bamako age structure; it does not provide commune × age denominators.
load_census_age_database <- function(path = file.path("data_processed", "bamako_population_study_age_groups.xlsx")) {
  if (!file.exists(path)) {
    candidates <- file.path(c(".", "..", "../..", "../../.."), path)
    hit <- candidates[file.exists(candidates)]
    if (length(hit)) path <- hit[[1L]]
  }
  if (!file.exists(path)) stop("Base censitaire intégrée introuvable : ", path, call. = FALSE)
  as.data.frame(readxl::read_excel(path))
}

load_census_geography_database <- function() {
  path <- file.path("data_processed", "census_geography_population_2023.csv")
  if (!file.exists(path)) path <- file.path("..", path)
  if (file.exists(path)) {
    x <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
    x$source <- "INSTAT, Répertoire des localités du Mali 2023 (RGPH5)"
    aliases <- x[x$level == "arrondissement" & x$parent_region == "Bandiagara", , drop = FALSE]
    # Backward-compatible Bamako labels: old Communes I–VI correspond to
    # the first six 2023 arrondissements; keep the source label explicit.
    bam <- x[x$level == "arrondissement" & x$parent_region == "District de Bamako", , drop = FALSE]
    if (nrow(bam) >= 6) {
      bam <- bam[seq_len(6), , drop = FALSE]
      bam$geography <- paste("Commune", c("I", "II", "III", "IV", "V", "VI"))
      bam$level <- "commune"
      bam$source <- "INSTAT RGPH5 2023; alias historique Commune I–VI vers arrondissement 1–6"
      x <- rbind(x, bam[seq_len(6), names(x)])
    }
    return(x)
  }
  data.frame(level = c("pays", "region", "district"), geography = c("Mali", "District de Bamako", "District de Bamako"), population = c(22395489, 4227569, 4227569), source = "RGPH5, population de droit, texte PDF", stringsAsFactors = FALSE)
}

build_census_population <- function(geographies, age_groups = NULL, level = "commune", age_path = NULL) {
  if (!length(geographies)) stop("Sélectionnez au moins une zone géographique.", call. = FALSE)
  if (is.null(age_path)) age_path <- file.path("data_processed", "bamako_population_study_age_groups.xlsx")
  ages <- load_census_age_database(age_path)
  if (is.null(age_groups) || !length(age_groups)) age_groups <- unique(ages$age_group)
  ages <- ages[ages$age_group %in% age_groups, , drop = FALSE]
  if (!nrow(ages)) stop("Aucune tranche d'âge sélectionnée ne correspond à la base du recensement.", call. = FALSE)
  geo_db <- load_census_geography_database()
  shares <- ages$population / sum(load_census_age_database(age_path)$population)
  rows <- lapply(geographies, function(g) {
    hit <- geo_db[geo_db$level == level & geo_db$geography == g, , drop = FALSE]
    if (level == "district" && g == "District de Bamako" && !nrow(hit)) hit <- geo_db[geo_db$level == "district" & geo_db$geography == "Bamako", , drop = FALSE]
    if (level == "pays" && g == "Mali") hit <- data.frame(population=22395489, source="RGPH5 2022", stringsAsFactors=FALSE)
    total <- if (nrow(hit)) hit$population[[1L]] else NA_real_
    source <- if (nrow(hit)) hit$source[[1L]] else "Non trouvé dans la base intégrée"
    type <- if (nrow(hit)) "official total + estimated age distribution" else "estimated planning denominator"
    data.frame(commune=g, age_group=ages$age_group, population=if (is.na(total)) NA_real_ else pmax(1, round(total * shares)), value_type=type, population_source=source, stringsAsFactors=FALSE)
  })
  out <- do.call(rbind, rows)
  if (anyNA(out$population)) attr(out, "warning") <- "Une ou plusieurs zones n'ont pas de population officielle dans la base intégrée. Ajoutez la source correspondante avant l'analyse finale."
  else if (any(out$value_type != "official total + official age distribution")) attr(out, "warning") <- "Les totaux géographiques sont officiels, mais la répartition par âge est une estimation basée sur la structure d'âge de Bamako."
  out
}
