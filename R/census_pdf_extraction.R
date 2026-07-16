extract_pdf_text <- function(pdf, pages = NULL) {
  exe <- Sys.which("pdftotext"); if (!nzchar(exe)) stop("pdftotext est requis.", call. = FALSE)
  out <- tempfile(fileext=".txt"); args <- c("-layout")
  if (!is.null(pages)) args <- c(args,"-f",min(pages),"-l",max(pages))
  status <- system2(exe,c(args,pdf,out)); if(status!=0) stop("Échec extraction PDF.",call.=FALSE)
  readLines(out,warn=FALSE,encoding="UTF-8")
}

validate_transcription <- function(extracted, official) {
  merge(extracted,official,all=TRUE) |>
    transform(difference=extracted_value-official_value, validation_status=ifelse(is.na(extracted_value)|is.na(official_value),"REVIEW",ifelse(extracted_value==official_value,"MATCH","MISMATCH")))
}
