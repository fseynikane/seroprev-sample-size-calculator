standardize_site_name <- function(x) trimws(gsub("\\s+"," ",toupper(x)))

validate_sampling_frame <- function(frame) {
  required <- c("commune","CSCom","age_group","population","population_source","value_type","selected_for_study","source_reference","validation_status")
  miss <- setdiff(required,names(frame)); if(length(miss)) stop("Sampling frame incomplet : ",paste(miss,collapse=", "),call.=FALSE)
  frame
}
