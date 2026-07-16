report_palette <- list(primary = "#176B65", dark = "#0B514B", pale = "#E8F3F1", warning = "#FFF3CD", border = "#D9E4E2", text = "#1F2933")
report_brand <- "Seroprev Sample Size Calculator"
report_author <- "Dr Fousseyni KANE · fouskane@icermali.org · +223 74544044"
report_copyright <- paste(report_author, "· UCRC Data Science Unit · Copyright 2026 · ucrcdatascience@icermali.org")
report_labels <- function(language = c("fr", "en")) {
  language <- match.arg(language)
  if (language == "en") return(list(generated = "Generated on", summary = "Executive summary", limits = "Limitations and traceability", note = "Precision-based assessment and power-based assessment are presented separately. Weights remain theoretical until observed counts are available."))
  list(generated = "Généré le", summary = "Résumé exécutif", limits = "Limites et traçabilité", note = "L'évaluation de précision et l'évaluation de puissance sont présentées séparément. Les poids restent théoriques jusqu'à disponibilité des effectifs observés.")
}

safe_sheet_name <- function(x) substr(gsub("[\\[\\]:*?/\\\\]", "_", x), 1, 31)

export_results_excel <- function(path, results, language = "fr", title = report_brand) {
  if (!requireNamespace("openxlsx", quietly = TRUE)) stop("Le package openxlsx est requis pour l'export Excel.", call. = FALSE)
  wb <- openxlsx::createWorkbook(creator = report_author)
  openxlsx::modifyBaseFont(wb, fontSize = 10, fontName = "Aptos")
  title_style <- openxlsx::createStyle(fontName = "Aptos Display", fontSize = 16, textDecoration = "bold", fontColour = "#FFFFFF", fgFill = report_palette$primary, halign = "left", valign = "center")
  header_style <- openxlsx::createStyle(fontName = "Aptos", fontSize = 10, textDecoration = "bold", fontColour = "#FFFFFF", fgFill = report_palette$dark, halign = "center", valign = "center", border = "Bottom", borderColour = report_palette$border)
  note_style <- openxlsx::createStyle(fontColour = "#6B4E00", fgFill = report_palette$warning, wrapText = TRUE, valign = "top")
  body_style <- openxlsx::createStyle(fontName = "Aptos", fontSize = 9, border = "Bottom", borderColour = report_palette$border, valign = "center")
  openxlsx::addWorksheet(wb, "README", tabColour = report_palette$primary)
  openxlsx::mergeCells(wb, "README", rows = 1, cols = 1:6); openxlsx::writeData(wb, "README", title, startRow = 1, startCol = 1); openxlsx::addStyle(wb, "README", title_style, rows = 1, cols = 1:6, gridExpand = TRUE)
  openxlsx::writeData(wb, "README", data.frame(section = c("Date", "Distinction méthodologique", "Avertissement", "Contenu"), value = c(format(Sys.Date(), "%d/%m/%Y"), "Precision-based assessment et Power-based assessment sont séparés.", "Les poids sont théoriques tant que les effectifs observés ne sont pas disponibles.", paste(names(results), collapse = ", "))), startRow = 3, headerStyle = header_style, borders = "rows")
  openxlsx::addStyle(wb, "README", body_style, rows = 4:7, cols = 1:2, gridExpand = TRUE); openxlsx::addStyle(wb, "README", note_style, rows = 5:6, cols = 2, gridExpand = TRUE)
  openxlsx::setColWidths(wb, "README", cols = 1, widths = 28); openxlsx::setColWidths(wb, "README", cols = 2, widths = 100); openxlsx::freezePane(wb, "README", firstActiveRow = 3)
  for (nm in names(results)) {
    x <- as.data.frame(results[[nm]])
    if (!nrow(x) && !ncol(x)) next
    sn <- safe_sheet_name(nm); openxlsx::addWorksheet(wb, sn, tabColour = report_palette$primary)
    openxlsx::mergeCells(wb, sn, rows = 1, cols = 1:max(1, ncol(x))); openxlsx::writeData(wb, sn, nm, startRow = 1, startCol = 1); openxlsx::addStyle(wb, sn, title_style, rows = 1, cols = seq_len(max(1, ncol(x))), gridExpand = TRUE)
    openxlsx::writeData(wb, sn, x, startRow = 3, startCol = 1, headerStyle = header_style, borders = "rows", withFilter = TRUE)
    openxlsx::addStyle(wb, sn, body_style, rows = 4:(nrow(x) + 3), cols = seq_len(ncol(x)), gridExpand = TRUE, stack = TRUE)
    openxlsx::setColWidths(wb, sn, cols = seq_len(ncol(x)), widths = "auto", ignoreMergedCells = TRUE)
    openxlsx::freezePane(wb, sn, firstActiveRow = 3, firstActiveCol = if (ncol(x) > 5) 2 else 1)
    openxlsx::pageSetup(wb, sn, orientation = if (ncol(x) > 7) "landscape" else "portrait", fitToWidth = 1, fitToHeight = 0)
    openxlsx::setHeaderFooter(wb, sn, header = c("", paste0("&B", nm, "&B"), ""), footer = c("", report_copyright, "Page &P of &N"))
  }
  openxlsx::saveWorkbook(wb, path, overwrite = TRUE)
  invisible(path)
}

export_results_csv <- function(path, data) utils::write.csv(data, path, row.names = FALSE, na = "")

make_flextable_report <- function(x) {
  ft <- flextable::flextable(utils::head(as.data.frame(x), 100))
  ft <- flextable::theme_vanilla(ft)
  ft <- flextable::font(ft, fontname = "Aptos", part = "all")
  ft <- flextable::fontsize(ft, size = 8, part = "all")
  ft <- flextable::bg(ft, bg = report_palette$dark, part = "header")
  ft <- flextable::color(ft, color = "#FFFFFF", part = "header")
  ft <- flextable::bold(ft, bold = TRUE, part = "header")
  ft <- flextable::align(ft, align = "center", part = "header")
  ft <- flextable::valign(ft, valign = "center", part = "all")
  ft <- flextable::padding(ft, padding = 4, part = "all")
  ft <- flextable::autofit(ft)
  if (ncol(as.data.frame(x)) > 7) ft <- flextable::fit_to_width(ft, max_width = 6.7)
  flextable::set_table_properties(ft, layout = "autofit", width = 1)
}

export_report_docx <- function(path, results, title = report_brand, language = "fr") {
  if (!requireNamespace("officer", quietly = TRUE) || !requireNamespace("flextable", quietly = TRUE)) stop("Les packages officer et flextable sont requis pour le rapport Word.", call. = FALSE)
  doc <- officer::read_docx()
  doc <- officer::body_set_default_section(doc, officer::prop_section(page_size = officer::page_size(orient = "portrait"), page_mar = officer::page_mar(top = 0.65, bottom = 0.65, left = 0.7, right = 0.7)))
  doc <- officer::body_add_par(doc, title, style = "heading 1")
  lab <- report_labels(language)
  doc <- officer::body_add_par(doc, paste(lab$generated, format(Sys.Date(), "%d/%m/%Y")), style = "Normal")
  doc <- officer::body_add_par(doc, lab$summary, style = "heading 2")
  doc <- officer::body_add_par(doc, lab$note, style = "Normal")
  for (nm in names(results)) {
    x <- results[[nm]]; if (!is.data.frame(x)) next
    doc <- officer::body_add_par(doc, nm, style = "heading 2")
    doc <- flextable::body_add_flextable(doc, make_flextable_report(x))
    doc <- officer::body_add_par(doc, "", style = "Normal")
  }
  doc <- officer::body_add_par(doc, lab$limits, style = "heading 2")
  doc <- officer::body_add_par(doc, paste(lab$note, "Les estimations de dénominateur ou de ventilation par âge doivent être distinguées des valeurs officielles du recensement."), style = "Normal")
  doc <- officer::body_add_par(doc, report_copyright, style = "Normal")
  print(doc, target = path); invisible(path)
}

html_table <- function(x) {
  x <- as.data.frame(x)
  head <- paste0("<thead><tr>", paste0("<th>", gsub("&", "&amp;", names(x)), "</th>", collapse = ""), "</tr></thead>")
  rows <- apply(utils::head(x, 100), 1, function(r) paste0("<tr>", paste0("<td>", gsub("&", "&amp;", gsub("<", "&lt;", as.character(r))), "</td>", collapse = ""), "</tr>"))
  paste0("<table class='report-table'>", head, "<tbody>", paste(rows, collapse = ""), "</tbody></table>")
}

build_report_html <- function(results, title = report_brand, language = "fr") {
  lab <- report_labels(language)
  cards <- if ("Overall_Sample_Size" %in% names(results)) {
    x <- results$Overall_Sample_Size[1, , drop = FALSE]
    paste0("<div class='cards'>", paste0("<div class='card'><span>", names(x), "</span><strong>", as.character(x[1, ]), "</strong></div>", collapse = ""), "</div>")
  } else ""
  blocks <- vapply(names(results), function(nm) { x <- results[[nm]]; if (!is.data.frame(x)) return(""); paste0("<section><h2>", nm, "</h2>", html_table(x), "</section>") }, character(1))
  css <- "body{font-family:Arial,sans-serif;color:#1F2933;background:#F6F8F8;margin:0}.wrap{max-width:1200px;margin:auto;background:white;padding:36px 48px;min-height:100vh}h1{color:#0B514B;border-bottom:5px solid #176B65;padding-bottom:14px}h2{color:#176B65;margin-top:32px;border-left:5px solid #176B65;padding-left:10px}.meta{color:#667085}.cards{display:flex;gap:14px;flex-wrap:wrap;margin:22px 0}.card{background:#E8F3F1;border-radius:8px;padding:14px 18px;min-width:150px}.card span{display:block;font-size:11px;color:#4B635F;text-transform:uppercase}.card strong{font-size:22px;color:#0B514B}.report-table{border-collapse:collapse;width:100%;font-size:12px;margin:12px 0 24px}.report-table th{background:#0B514B;color:#fff;text-align:left;padding:8px}.report-table td{padding:7px;border-bottom:1px solid #D9E4E2}.report-table tr:nth-child(even){background:#F6F8F8}.note{background:#FFF3CD;border-left:5px solid #D39E00;padding:12px;margin:18px 0}@media(max-width:700px){.wrap{padding:22px}.report-table{font-size:10px}.report-table{display:block;overflow-x:auto}}"
  paste0("<!doctype html><html lang='", language, "'><head><meta charset='utf-8'><title>", title, "</title><style>", css, ".report-footer{margin-top:42px;padding-top:12px;border-top:1px solid #D9E4E2;color:#667085;font-size:11px;text-align:center}</style></head><body><main class='wrap'><h1>", title, "</h1><p class='meta'>", lab$generated, " ", Sys.Date(), "</p><div class='note'>", lab$note, "</div>", cards, paste(blocks, collapse = ""), "<footer class='report-footer'>", report_copyright, "</footer></main></body></html>")
}

export_report_html <- function(path, results, title = report_brand, language = "fr") {
  writeLines(build_report_html(results, title, language), path, useBytes = TRUE); invisible(path)
}
