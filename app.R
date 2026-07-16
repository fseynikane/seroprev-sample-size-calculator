library(shiny); library(bslib); library(DT); library(ggplot2)
invisible(lapply(list.files("R",pattern="\\.R$",full.names=TRUE),source))
`%||%` <- function(x, y) if (is.null(x)) y else x

census_geo <- tryCatch(load_census_geography_database(), error = function(e) data.frame(level=character(), geography=character()))
geo_choices <- list(
  site = tryCatch(unique(trimws(as.character(readxl::read_excel(file.path("data_processed", "r01_selected_sites.xlsx"))[[2]]))), error = function(e) character()),
  commune = unique(c(paste("Commune", c("I","II","III","IV","V","VI")), census_geo$geography[census_geo$level == "commune"])),
  cercle = sort(unique(census_geo$geography[census_geo$level == "cercle"])),
  region = sort(unique(census_geo$geography[census_geo$level == "region"])),
  pays = "Mali"
)

ui <- page_navbar(
  title="Seroprev Sample Size Calculator", theme=bs_theme(version=5,primary="#176B65"),
  nav_panel("Données", layout_sidebar(
    sidebar=tagList(
      selectInput("geo_level", "Niveau géographique", c("Site / CSCom"="site", "Commune"="commune", "Cercle"="cercle", "Région"="region", "Mali"="pays")),
      selectizeInput("geographies", "Zones/sites ciblés", choices=geo_choices$commune, selected=NULL, multiple=TRUE, options=list(create=TRUE, plugins=c("remove_button"))),
      checkboxGroupInput("age_groups", "Tranches d'âge", choices=c("1-9","10-19","20-39","40-59","60-69","70-79","80+"), selected=c("1-9","10-19","20-39","40-59","60-69","70-79","80+")),
      helpText("Toutes les communes de Bamako sont affichées. Décochez simplement celles qui ne doivent pas entrer dans le calcul. Les dénominateurs sont construits automatiquement à partir de la base du recensement intégrée."),
      downloadButton("download_template_data","Voir le modèle de structure")
    ),
    card(card_header("Base censitaire intégrée"),uiOutput("data_status"),uiOutput("census_warning"),DTOutput("population_table"))
  )),
  nav_panel("Paramètres", layout_sidebar(sidebar=tagList(
    radioButtons("mode","Mode",c("A - taille fixée"="A","B - taille nécessaire"="B"),inline=TRUE),
    conditionalPanel("input.mode == 'A'",numericInput("fixed_n","Taille prévue",1500,min=1),radioButtons("size_basis","Cette taille est",c("à recruter"="recruit","analysable après pertes"="evaluable"))),
    sliderInput("prevalence","Séroprévalence attendue",.01,.50,.20,.01),numericInput("margin","Marge cible",.025,.001,.25,.005),
    sliderInput("confidence","Confiance",.80,.999,.95,.005),numericInput("deff","DEFF",2,1,10,.1),sliderInput("dropout","Non-réponse/pertes",0,.8,.20,.01),
    numericInput("minimum","Minimum par strate",30,0,500,1),selectInput("allocation_method","Allocation",c("Proportionnelle"="proportional","Minimum"="minimum","Neyman"="neyman","Optimale avec coût"="optimal")),
    radioButtons("allocation_level","Séquence",c("Directe commune × âge"="direct","Hiérarchique commune puis âge"="hierarchical")),
    checkboxInput("fpc","Correction pour population finie",FALSE),selectInput("ci_method","IC",c("Wilson"="wilson","Wald"="wald")),
    checkboxInput("power_on","Activer le test d’hypothèse",FALSE),conditionalPanel("input.power_on",numericInput("p0","p0",.10,0.001,.999,.01),numericInput("p1","p1",.15,.001,.999,.01),numericInput("alpha","Alpha",.05,.001,.2,.01),sliderInput("target_power","Puissance cible",.80,.99,.80,.01),selectInput("alternative","Test",c("Bilatéral"="two.sided","Unilatéral"="one.sided"))),
    actionButton("calculate","Calculer",class="btn-primary")
  ),card(card_header("Paramètres et résultats"),DTOutput("parameters"),verbatimTextOutput("interpretation_fr"),verbatimTextOutput("interpretation_en")))),
  nav_panel("Precision-based assessment",DTOutput("scenarios"),plotOutput("precision_plot")),
  nav_panel("Power-based assessment",uiOutput("power_note"),DTOutput("power_table")),
  nav_panel("Allocations",navset_card_tab(nav_panel("Commune × âge",DTOutput("allocation_table")),nav_panel("Commune",DTOutput("commune_table")),nav_panel("Âge",DTOutput("age_table")),nav_panel("Cohortes 60/40",DTOutput("cohort_table")),nav_panel("Diagnostics",DTOutput("diagnostics"))),plotOutput("heatmap")),
  nav_panel("Exports",h5("Choisir un format de rapport"),actionButton("choose_xlsx","Excel complet",class="btn-primary"),actionButton("choose_docx","Rapport Word",class="btn-primary"),actionButton("choose_html","Rapport HTML",class="btn-primary"),tags$hr(),downloadButton("download_allocation","CSV allocation"),downloadButton("download_weights","CSV poids"),downloadButton("download_plot","Graphique PNG"),downloadButton("download_template","Modèle Excel"),tags$hr(),p("Auteur : Dr Fousseyni KANE · fouskane@icermali.org · +223 74544044"),p("UCRC Data Science Unit · Copyright 2026 · ucrcdatascience@icermali.org"),p("Les poids affichés sont théoriques tant que les effectifs observés ne sont pas disponibles."))
)

server <- function(input,output,session) {
  observeEvent(input$geo_level, {
    vals <- geo_choices[[input$geo_level]] %||% character()
    updateSelectizeInput(session, "geographies", choices=vals, selected=character(), server=TRUE)
  }, ignoreInit=TRUE)
  population <- reactive({
    targets <- trimws(input$geographies %||% character())
    targets <- targets[nzchar(targets)]
    validate(need(length(targets) > 0, "Sélectionnez au moins une commune ou un site."))
    build_census_population(targets, input$age_groups, input$geo_level)
  })
  output$data_status <- renderUI({ div(class="alert alert-info","Aucune importation de données n'est nécessaire : les effectifs sont construits depuis la base censitaire intégrée.") })
  output$census_warning <- renderUI({
    d <- tryCatch(population(), error = function(e) NULL)
    w <- if (!is.null(d)) attr(d, "warning") else NULL
    if (is.null(w)) div(class="alert alert-success", "Population générée à partir de la base censitaire intégrée.") else div(class="alert alert-warning", w)
  })
  output$population_table <- renderDT(datatable(population(),options=list(pageLength=10,scrollX=TRUE)))
  result <- eventReactive(input$calculate,{
    d <- population(); N <- sum(d$population)
    if(input$mode=="A") n <- if(input$size_basis=="recruit") input$fixed_n else ceiling(input$fixed_n/(1-input$dropout)) else {
      prec <- sample_size_precision(input$prevalence,input$margin,input$confidence,input$deff,input$dropout,N,input$fpc)
      n <- prec$n_recruit
      if(input$power_on) n <- max(n,sample_size_power(input$p0,input$p1,input$target_power,input$alpha,input$alternative,input$deff,input$dropout)$n_recruit)
    }
    if(input$allocation_level=="hierarchical" && input$allocation_method=="proportional") alloc <- allocate_hierarchical(d,n) else alloc <- switch(input$allocation_method,proportional=allocate_proportional(d,n),minimum=allocate_minimum(d,n,input$minimum),neyman=allocate_neyman(d,n,FALSE),optimal=allocate_neyman(d,n,TRUE))
    weights <- calculate_weights(alloc); scenarios <- scenario_analysis(n,input$dropout,input$deff,c(.05,.10,.15,.20,.30,.50),input$confidence,input$margin,input$ci_method,if(input$power_on) input$p0 else NULL,if(input$power_on) input$p1 else NULL,input$alpha,input$alternative)
    cohorts <- allocate_cohorts(d,n,c(.6,.4),dropout=input$dropout)
    list(n=n,alloc=alloc,weights=weights,scenarios=scenarios,cohorts=cohorts,diag=diagnose_strata(alloc,input$prevalence,input$minimum),N=N)
  },ignoreInit=FALSE)
  output$parameters <- renderDT({r<-result(); datatable(data.frame(parameter=c("Population totale","Recrutement","Analysable","Effectif statistique effectif","DEFF","Dropout"),value=c(r$N,r$n,floor(r$n*(1-input$dropout)),floor(r$n*(1-input$dropout))/input$deff,input$deff,input$dropout)),options=list(dom='t'))})
  output$scenarios <- renderDT(datatable(result()$scenarios,options=list(scrollX=TRUE)))
  output$power_note <- renderUI(if(!input$power_on) div(class="alert alert-info","Aucune puissance calculée : renseignez p0 et p1 et activez le test d’hypothèse.") else div(class="alert alert-success","Puissance calculée pour H0 : p=p0 contre H1 : p=p1."))
  output$power_table <- renderDT({if(!input$power_on)return(NULL);datatable(power_assessment(result()$n,input$dropout,input$deff,input$p0,input$p1,input$alpha,input$alternative),options=list(dom='t'))})
  output$allocation_table <- renderDT(datatable(result()$weights,options=list(scrollX=TRUE,pageLength=10)))
  output$commune_table <- renderDT(datatable(summarise_allocation(result()$alloc,"commune",input$dropout),options=list(scrollX=TRUE)))
  output$age_table <- renderDT(datatable(summarise_allocation(result()$alloc,"age_group",input$dropout),options=list(scrollX=TRUE)))
  output$cohort_table <- renderDT(datatable(result()$cohorts,options=list(scrollX=TRUE,pageLength=10)))
  output$diagnostics <- renderDT(datatable(result()$diag,options=list(scrollX=TRUE)))
  output$heatmap <- renderPlot(plot_heatmap(result()$alloc))
  output$precision_plot <- renderPlot({r<-result();ggplot(r$scenarios,aes(prevalence,margin_error))+geom_line(color="#176B65")+geom_point()+geom_hline(yintercept=input$margin,lty=2,color="#B33A3A")+scale_x_continuous(labels=scales::percent)+scale_y_continuous(labels=scales::percent)+theme_minimal()+labs(x="Prévalence",y="Marge d’erreur")})
  output$interpretation_fr <- renderText({r<-result();x<-r$scenarios[which.min(abs(r$scenarios$prevalence-input$prevalence)),];automatic_interpretation(r$n,input$dropout,input$deff,x$prevalence,x$margin_error,input$margin,sum(!r$diag$analysis_possible),"fr")})
  output$interpretation_en <- renderText({r<-result();x<-r$scenarios[which.min(abs(r$scenarios$prevalence-input$prevalence)),];automatic_interpretation(r$n,input$dropout,input$deff,x$prevalence,x$margin_error,input$margin,sum(!r$diag$analysis_possible),"en")})
  report_results <- reactive({r<-result();list(Parameters=data.frame(parameter=c("N","n","DEFF","dropout"),value=c(r$N,r$n,input$deff,input$dropout)),Overall_Sample_Size=data.frame(n_recruit=r$n,n_evaluable=floor(r$n*(1-input$dropout)),n_effective=floor(r$n*(1-input$dropout))/input$deff),Commune_Allocation=summarise_allocation(r$alloc,"commune",input$dropout),Age_Allocation=summarise_allocation(r$alloc,"age_group",input$dropout),Commune_Age_Allocation=r$alloc,Cohort_Allocation=r$cohorts,Scenario_Analysis=r$scenarios,Sampling_Weights=r$weights,Diagnostics=r$diag)})
  show_report_language <- function(format_id, output_id, label) {
    showModal(modalDialog(title=paste("Langue du rapport —", label), selectInput("report_language", "Choisir la langue", c("Français"="fr","English"="en"), selected="fr"), footer=tagList(modalButton("Annuler"), downloadButton(output_id, paste("Télécharger", label), class="btn-primary")), easyClose=TRUE))
  }
  observeEvent(input$choose_xlsx, show_report_language("xlsx", "download_xlsx", "Excel"))
  observeEvent(input$choose_docx, show_report_language("docx", "download_docx", "Word"))
  observeEvent(input$choose_html, show_report_language("html", "download_html", "HTML"))
  output$download_xlsx <- downloadHandler("Seroprev_Sample_Size_Calculator_results.xlsx",function(file){export_results_excel(file,report_results(),language=input$report_language %||% "fr",title=report_brand)})
  output$download_allocation <- downloadHandler("allocation_finale.csv",function(file)export_results_csv(file,result()$alloc))
  output$download_weights <- downloadHandler("poids.csv",function(file)export_results_csv(file,result()$weights))
  output$download_docx <- downloadHandler("Seroprev_Sample_Size_Calculator_report.docx", function(file) export_report_docx(file, report_results(), title=report_brand, language=input$report_language))
  output$download_html <- downloadHandler("Seroprev_Sample_Size_Calculator_report.html", function(file) export_report_html(file, report_results(), title=report_brand, language=input$report_language))
  output$download_plot <- downloadHandler("allocation_heatmap.png", function(file) { png(file, width=1400, height=900, res=140); print(plot_heatmap(result()$alloc)); dev.off() })
  output$download_template <- downloadHandler("population_template.xlsx",function(file)file.copy(file.path("inst","templates","population_template.xlsx"),file,overwrite=TRUE))
  output$download_template_data <- downloadHandler("population_template_matrix.xlsx",function(file)file.copy(file.path("inst","templates","population_template.xlsx"),file,overwrite=TRUE))
}
shinyApp(ui,server)
