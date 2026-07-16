plot_allocation <- function(data, x, y = "allocation_final", title = NULL) {
  ggplot2::ggplot(data, ggplot2::aes(x=.data[[x]], y=.data[[y]])) + ggplot2::geom_col(fill="#176B65") +
    ggplot2::labs(x=NULL,y=NULL,title=title) + ggplot2::theme_minimal(base_size=12) + ggplot2::theme(axis.text.x=ggplot2::element_text(angle=35,hjust=1))
}

plot_heatmap <- function(data) ggplot2::ggplot(data,ggplot2::aes(age_group,commune,fill=allocation_final))+
  ggplot2::geom_tile(color="white")+ggplot2::scale_fill_gradient(low="#E9F5F2",high="#0B514B")+ggplot2::theme_minimal()+ggplot2::labs(x="Âge",y="Commune",fill="n")
