# Load libraries
library(shiny)
library(shinydashboard)
library(RSQLite)
library(DBI)
library(sf)
library(dplyr)
library(rgeoda)
library(leaflet)
library(shinyWidgets)

# App ui
ui <- dashboardPage(
  skin = "purple",  # Correctly placed skin parameter
  dashboardHeader(title = "Demo v.0.1.0"),
  dashboardSidebar(
    sidebarMenu(

      menuItem("Análise de indicadores", tabName = "lisa_indx", icon = icon("chart-bar")), # Add this line
      # Dropdown for variable selection
      selectInput("var_type", "Seleccione o tipo de indicador:",
                  choices = c("Saúde", "Ambiental")),

      # Dynamic UI for selecting specific variable
      uiOutput("var_select"),

      # Dropdown for selecting region
      selectInput("region", "Seleccione a região(UF):",
                  choices = list(
                    "Rondônia" = "RO", "Acre" = "AC", "Amazonas" = "AM",
                    "Roraima" = "RR", "Pará" = "PA", "Amapá" = "AP", "Tocantins" = "TO",
                    "Maranhão" = "MA", "Piauí" = "PI", "Ceará" = "CE", "Rio Grande do Norte" = "RN",
                    "Paraíba" = "PB", "Pernambuco" = "PE", "Alagoas" = "AL", "Sergipe" = "SE",
                    "Bahia" = "BA", "Minas Gerais" = "MG", "Espírito Santo" = "ES",
                    "Rio de Janeiro" = "RJ", "São Paulo" = "SP", "Paraná" = "PR",
                    "Santa Catarina" = "SC", "Rio Grande do Sul" = "RS",
                    "Mato Grosso do Sul" = "MS", "Mato Grosso" = "MT", "Goiás" = "GO",
                    "Distrito Federal" = "DF")
      ),

      # Action button to run LISA analysis
      actionButton("run_lisa", "Ver mapa de Clusters"),

      menuItem("Sobre o aplicativo",
               icon = icon("info-circle"),
               # Adding text content using HTML
               tags$div(
                 HTML("<p>Este aplicativo Web é uma ferramenta<br> que permite aos usuários analisar<br> indicadores ambientais e de saúde,<br> e visualizar clusters espaciais<br> estatisticamente significativos <br> e localizações atípicas (outliers)<br> mediante mapas interativos<br>
e animados. Para obter mais<br> informações sobre a abordagem<br> estatística e processamento de dados,<br> consulte a <a href='https://github.com/mairamorenoc' target='_blank'>documentação do projeto</a>.</p>")
               )
      )

    )

  ),

  dashboardBody(
    tabItems(
      tabItem(tabName = "lisa_indx",
              tabBox(
                width = 12,
                tabPanel("Mapas",
                         fluidRow(
                           box (title = "Serie temporal de Clusters Espaciais e Outliers detectados",
                                status = "primary",
                                solidHeader = TRUE,  
                                width = 12,
                                htmlOutput("map_info"),
                                uiOutput("slider_ui"),
                                leafletOutput("lisa_map"),
                                htmlOutput("map_legend")
                           )

                         )

                ), # LISA Analysis tab

                tabPanel("Relatório",
                         fluidRow(
                           box(title = "Relatório",
                               status = "warning",
                               solidHeader = TRUE,
                               width = 6,
                               htmlOutput("page_info")
                           )
                         )
                )
              )
      )
    )
  )
)
