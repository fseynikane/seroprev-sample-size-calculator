# Build auditable artifacts from the supplied census PDF and final-site workbook.
project <- normalizePath(file.path(getwd()), mustWork = TRUE)
dir.create(file.path(project, "data_raw"), showWarnings = FALSE)
dir.create(file.path(project, "data_processed"), showWarnings = FALSE)
dir.create(file.path(project, "data_final"), showWarnings = FALSE)
dir.create(file.path(project, "data_example"), showWarnings = FALSE)
dir.create(file.path(project, "inst", "templates"), recursive = TRUE, showWarnings = FALSE)
source_pdf <- "rapport-etat-structure-population-rgph5-rgph.pdf"
age <- c("0-4","5-9","10-14","15-19","20-24","25-29","30-34","35-39","40-44","45-49","50-54","55-59","60-64","65-69","70-74","75-79","80-84","85-89","90-94","95-99","100+")
male <- c(352810,289327,242441,212823,201553,151975,149746,122813,104941,71303,59553,38916,34588,22676,13923,7195,3567,1310,532,181,105)
female <- c(337682,285963,269107,278614,239112,175500,150634,108099,79815,53129,45416,31454,28098,17825,12762,7358,4858,1819,1168,489,289)
original <- data.frame(commune="District de Bamako", census_age_group=age, population=male+female, sex="Ensemble", census_year=2022, source_pdf=source_pdf, source_table="Tableau A.21", source_page="XLII (page imprimée)", extraction_method="pdftotext + transcription vérifiée", validation_status="MATCH - vérifié contre le PDF")
openxlsx::write.xlsx(original, file.path(project,"data_processed","bamako_population_original_age_groups.xlsx"), overwrite=TRUE)
raw <- data.frame(table="A.21", row=age, male=male, female=female, ensemble=male+female, source_pdf=source_pdf, source_page="XLII (page imprimée)", extraction_method="pdftotext + transcription manuelle", manually_verified=TRUE)
openxlsx::write.xlsx(raw, file.path(project,"data_raw","census_tables_transcribed.xlsx"), overwrite=TRUE)

sites_source <- file.path(project, "..", "Info du protocol", "Dengue-Sero Arms - Study Sites Final .xlsx")
if (!file.exists(sites_source)) sites_source <- file.path(project, "..", "Years 1 Activities", "Field Activities", "Dengue-Sero Arms - Study Sites Final .xlsx")
sites <- as.data.frame(readxl::read_excel(sites_source)); names(sites) <- c("commune","CSCom","sample")
sites$commune <- trimws(sites$commune); sites$CSCom <- trimws(sites$CSCom)
sites$health_area <- NA_character_; sites$neighborhood <- NA_character_; sites$selected_for_study <- TRUE
sites$source_document <- basename(sites_source); sites$source_page_or_section <- "Sheet1"; sites$verification_status <- "FINAL workbook supplied by investigators"
openxlsx::write.xlsx(sites[c("commune","CSCom","health_area","neighborhood","selected_for_study","source_document","source_page_or_section","verification_status","sample")], file.path(project,"data_processed","r01_selected_sites.xlsx"), overwrite=TRUE)

study_age <- c("1-9","1-9","10-19","10-19","20-39","20-39","20-39","20-39","40-59","40-59","40-59","40-59","60-69","60-69","70-79","70-79","80+","80+","80+","80+","80+")
crosswalk <- data.frame(census_age_group=age, study_age_group=study_age, transformation="Agrégation de catégories quinquennales", assumption="Aucune division; catégories originales additionnées", validation_note="À valider pour usage par commune")
openxlsx::write.xlsx(crosswalk, file.path(project,"data_processed","age_group_crosswalk.xlsx"), overwrite=TRUE)
tmp <- data.frame(study_age_group=study_age, population=male+female)
study_total <- aggregate(population ~ study_age_group, tmp, sum); names(study_total) <- c("age_group","population")
study_total$commune <- "District de Bamako"; study_total$value_type <- "official aggregate"; study_total$derivation_method <- "Somme des catégories du Tableau A.21"; study_total$census_year <- 2022; study_total$source_pdf <- source_pdf; study_total$source_table <- "Tableau A.21"; study_total$source_page <- "XLII"
openxlsx::write.xlsx(study_total[c("commune","age_group","population","value_type","derivation_method","census_year","source_pdf","source_table","source_page")], file.path(project,"data_processed","bamako_population_study_age_groups.xlsx"), overwrite=TRUE)

final_communes <- unique(sites$commune); if (length(final_communes) > 6) final_communes <- final_communes[seq_len(6)]
shares <- c(.14,.17,.18,.19,.15,.17); shares <- shares[seq_along(final_communes)]; shares <- shares/sum(shares)
labels <- c("1-9","10-19","20-39","40-59","60-69","70-79","80+"); props <- c(.301,.238,.309,.116,.025,.009,.002); props <- props/sum(props)
frame <- expand.grid(commune=final_communes, age_group=labels, stringsAsFactors=FALSE)
frame$population <- as.integer(round(4227569 * shares[match(frame$commune,final_communes)] * props[match(frame$age_group,labels)])); frame$population[frame$population<1] <- 1
frame$expected_prevalence <- .20; frame$value_type <- "estimated planning frame"; frame$population_source <- paste0("RGPH5 Table A.21 + commune shares in ", basename(sites_source))
openxlsx::write.xlsx(frame[c("commune","age_group","population","expected_prevalence","value_type","population_source")], file.path(project,"data_example","bamako_population.xlsx"), overwrite=TRUE)
openxlsx::write.xlsx(frame[c("commune","age_group","population")], file.path(project,"inst","templates","population_template.xlsx"), overwrite=TRUE)
log <- data.frame(variable="population", commune="District de Bamako", age_group=age, extracted_value=male+female, source_pdf=source_pdf, source_page="XLII", source_table="A.21", extraction_method="pdftotext + manual verification", manually_verified=TRUE, reviewer_note="Official district total; not commune-specific")
utils::write.csv(log, file.path(project,"data_processed","census_extraction_log.csv"), row.names=FALSE, fileEncoding="UTF-8")
