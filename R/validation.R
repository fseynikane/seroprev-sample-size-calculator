required_population_columns <- c("commune", "age_group", "population")

# Accept the user-facing matrix layout as well as the canonical long layout.
# Matrix A (requested): age_group in rows, communes/sites in columns.
# Matrix B: commune/site in rows, age groups in columns.
population_matrix_to_long <- function(data) {
  nms <- names(data)
  if (all(required_population_columns %in% nms)) return(data)
  age_col <- intersect(c("age_group", "age", "tranche_age", "groupe_age"), nms)
  if (length(age_col) == 1L) {
    id <- age_col[[1L]]
    geo <- setdiff(nms, c(id, "level", "geo_level", "region", "cercle", "parent", "source"))
    geo <- geo[vapply(data[geo], function(x) is.numeric(x) || is.integer(x) || (is.character(x) && any(nzchar(x))), logical(1))]
    if (length(geo)) {
      rows <- lapply(geo, function(g) data.frame(commune = g, age_group = as.character(data[[id]]), population = data[[g]], stringsAsFactors = FALSE))
      out <- do.call(rbind, rows)
      out$geo_level <- "site"
      return(out)
    }
  }
  geo_col <- intersect(c("commune", "site", "name", "geo_name", "cercle", "region"), nms)
  if (length(geo_col) == 1L) {
    id <- geo_col[[1L]]
    age_cols <- setdiff(nms, c(id, "level", "geo_level", "region", "cercle", "parent", "source"))
    age_cols <- age_cols[vapply(data[age_cols], function(x) is.numeric(x) || is.integer(x), logical(1))]
    if (length(age_cols)) {
      out <- do.call(rbind, lapply(age_cols, function(a) data.frame(commune = as.character(data[[id]]), age_group = a, population = data[[a]], stringsAsFactors = FALSE)))
      out$geo_level <- if ("level" %in% nms) as.character(data$level[match(out$commune, data[[id]])]) else "site"
      return(out)
    }
  }
  data
}

validate_population_data <- function(data, aggregate_duplicates = FALSE) {
  if (!is.data.frame(data)) stop("Les données doivent être un tableau.", call. = FALSE)
  data <- population_matrix_to_long(as.data.frame(data))
  missing_cols <- setdiff(required_population_columns, names(data))
  if (length(missing_cols)) stop("Colonnes obligatoires manquantes : ", paste(missing_cols, collapse = ", "), call. = FALSE)
  out <- data
  if (!is.numeric(out$population)) {
    converted <- suppressWarnings(as.numeric(out$population))
    if (anyNA(converted) && !all(is.na(out$population))) stop("La colonne population doit être numérique.", call. = FALSE)
    out$population <- converted
  }
  if (anyNA(out$commune) || anyNA(out$age_group) || anyNA(out$population)) stop("Valeurs manquantes détectées dans les colonnes obligatoires.", call. = FALSE)
  if (any(out$population < 0)) stop("Les populations négatives sont interdites.", call. = FALSE)
  if (any(out$population == 0)) stop("Une strate possède une population nulle.", call. = FALSE)
  key <- paste(out$commune, out$age_group, sep = "\r")
  if (anyDuplicated(key)) {
    if (!aggregate_duplicates) stop("Doublons commune × age_group détectés. Activez l’agrégation des doublons.", call. = FALSE)
    # Population is additive; metadata are retained deterministically from the
    # first record rather than silently summed (which would corrupt variances,
    # costs or prevalences).
    groups <- unique(out[c("commune", "age_group")])
    pop <- stats::aggregate(population ~ commune + age_group, out, sum)
    metadata <- setdiff(names(out), c("commune", "age_group", "population"))
    if (length(metadata)) {
      first_meta <- out[!duplicated(key), c("commune", "age_group", metadata), drop = FALSE]
      out <- merge(pop, first_meta, by = c("commune", "age_group"), all.x = TRUE, sort = FALSE)
    } else out <- pop
  }
  out
}

read_population_file <- function(path, aggregate_duplicates = FALSE) {
  ext <- tolower(tools::file_ext(path))
  dat <- switch(ext,
    csv = utils::read.csv(path, check.names = FALSE, stringsAsFactors = FALSE),
    xlsx = readxl::read_excel(path),
    stop("Format non pris en charge. Utilisez CSV ou XLSX.", call. = FALSE)
  )
  validate_population_data(as.data.frame(dat), aggregate_duplicates)
}

read_site_filter <- function(path) {
  ext <- tolower(tools::file_ext(path))
  dat <- if (ext == "csv") utils::read.csv(path, check.names = FALSE, stringsAsFactors = FALSE) else if (ext == "xlsx") as.data.frame(readxl::read_excel(path)) else stop("Format de sites non pris en charge.", call. = FALSE)
  nms <- names(dat)
  candidate <- intersect(c("commune", "site", "Study site", "CSCom", "name", "geo_name"), nms)
  if (!length(candidate)) stop("Le fichier de sites doit contenir une colonne commune, site, CSCom ou name.", call. = FALSE)
  unique(trimws(as.character(dat[[candidate[[1L]]]])))
}
