# App server
server <- function(input, output, session) {
  # Initialize the map with Brazil's location
  output$lisa_map <- renderLeaflet({
    leaflet() %>%
      addTiles() %>%
      setView(lng = -51.9253, lat = -14.2350, zoom = 3) # Coordinates for Brazil
  })

  # Render HTML boxs in the "Mapas" tab
  output$map_info <- renderUI({
    HTML("<div style='border: 1px solid black; padding: 10px;'>
                <h4>Considerações para o uso e interpretação dos mapas</h4>
                <p>Use o <b>controle deslizante</b> ou o <b>botão de play</b> para navegar pelos anos que compõem a série histórica de dados do indicador selecionado. <b>Passe o mouse</b> sobre o mapa para explorar mais detalhes sobre o indicador analisado.</p>
                <p>As áreas de <b>cor vermelha</b> representam altas taxas do indicador ambiental ou de saúde analisado. As áreas de <b>cor</b> azul representam áreas onde as taxas do indicador analisado permanecem baixas.</p>
              </div>")
  })

  output$map_legend <- renderUI({
    HTML("<div style='border: 1px solid black; padding: 10px;'>
                <p>Este aplicativo utiliza dados coletados do Painel de Informações do <a href='https://mapas.climaesaude.icict.fiocruz.br/' target='_blank'>Observatório de Clima e Saúde (Icict/Fiocruz)</a>.</p>
                </div>")
  })

  # Render HTML box in the "Relatório" tab
  output$page_info <- renderUI({
    HTML("<div style='border: 1px solid black; padding: 10px;'>
                <h4>Página em construção.</h4>

              </div>")
  })


  # Connect to SQLite database
  db <- dbConnect(RSQLite::SQLite(), "db_indx.sqlite")

  # Close the connection when the app stops
  onStop(function() {
    dbDisconnect(db)
    message("Database connection closed.")
  })

  # Dynamically update variable selection based on category
  output$var_select <- renderUI({
    if (input$var_type == "Saúde") {
      selectInput("variable", "Seleccione um indicador de saúde:",
                  choices = c("Dengue" = "DENV", "Zika virus" = "ZIKV"))
    } else if (input$var_type == "Ambiental") {
      selectInput("variable", "Seleccione um indicador ambiental:",
                  choices = c("Concentração de Material Particulado" = "PM"))
    }
  })

  # Create reactive values to store LISA results and spatial_data
  lisa_results_all_years <- reactiveVal(NULL)
  spatial_data_reactive <- reactiveVal(NULL)
  leaflet_layers <- reactiveVal(NULL)  # Store Leaflet layers

  # Observe the action button and run LISA analysis when clicked
  observeEvent(input$run_lisa, {

    # Set variable prefix based on user input (DENV, ZIKV, PM)
    var_prefix <- input$variable

    # Construct the SQL query based on user selection
    query <- sprintf("SELECT * FROM indx_geojson WHERE SIGLA_UF = '%s'", input$region)

    # Read spatial data from the database using st_read (no need for geojson conversion)
    spatial_data <- st_read(db, query = query)

    # Transform the spatial data to WGS84 (EPSG:4326)
    spatial_data <- st_transform(spatial_data, crs = 4326)

    # Filter columns that match the variable prefix (DENV, ZIKV, PM) using grep
    matched_cols <- grep(paste0("^", var_prefix), colnames(spatial_data), value = TRUE)

    # Create weight matrix using rgeoda
    w <- queen_weights(spatial_data)

    # Initialize a list to store Leaflet layers for each year
    leaflet_layers_list <- list()

    # Loop through each year (each column that starts with the prefix) and calculate LISA
    for (col in matched_cols) {
      # Extract the year data as df
      year_data <- as.data.frame(spatial_data[[col]])

      # Handle missing values
      year_data[is.na(year_data)] <- 0

      # Run the LISA analysis using local_moran
      local_moran_result <- local_moran(w, year_data)

      # Extract LISA data (values, p-values, clusters)
      lms <- lisa_values(local_moran_result)
      cats <- lisa_clusters(local_moran_result, cutoff = 0.05)
      pvals <- lisa_pvalues(local_moran_result)

      # Update spatial_data with the LISA clusters for this year
      spatial_data$lisa_clusters <- cats
      spatial_data$lisa_pvalues <- pvals
      lisa_colors <- c("#F0F0F0", "#FF0000", "#0000FF", "#9e9ac8", "#f768a1")
      spatial_data$color <- sapply(spatial_data$lisa_clusters, function(x) lisa_colors[x + 1])

      # Store the spatial_data with the updated LISA clusters and colors as an sf object
      leaflet_layers_list[[col]] <- spatial_data  # Save spatial data (not leaflet object)
    }

    # Store the leaflet layers for all years
    leaflet_layers(leaflet_layers_list)

    # Show the slider and map now that the analysis is complete
    output$slider_ui <- renderUI({
      sliderInput("year_slider", "Data (ano):",
                  min = as.numeric(substr(matched_cols[1], nchar(var_prefix) + 2, nchar(matched_cols[1]))),
                  max = as.numeric(substr(matched_cols[length(matched_cols)], nchar(var_prefix) + 2, nchar(matched_cols[length(matched_cols)]))),
                  value = as.numeric(substr(matched_cols[1], nchar(var_prefix) + 2, nchar(matched_cols[1]))),
                  animate = animationOptions(interval = 2000, loop = FALSE))  # Slowing down animation (2 seconds per year)
    })

    # Render the base map with a fixed view on Brazil and preload all year layers as groups
    output$lisa_map <- renderLeaflet({
      map <- leaflet() %>%
        addTiles() %>%
        setView(lng = -51.9253, lat = -14.2350, zoom = 4)  # Set fixed zoom on Brazil region

      # Loop through and add each year's polygons to the map object
      for (year_column in matched_cols) {
        spatial_data <- leaflet_layers_list[[year_column]]
        map <- map %>%
          addPolygons(data = spatial_data,
                      fillColor = ~color,
                      color = "#333333",
                      weight = 0.2,
                      opacity = 1,
                      fillOpacity = 0.7,
                      label = ~paste("Municipio:", NM_MUN),
                      popup = ~paste("Cluster:", spatial_data$lisa_clusters, "P-valor:", spatial_data$lisa_pvalues),
                      group = year_column)
      }

      # Add layers control to toggle between the preloaded layers
      map %>%
        addLayersControl(overlayGroups = matched_cols, options = layersControlOptions(collapsed = TRUE))  # Enable layer switching
    })
  })

  # Define a vector for the custom labels based on LISA cluster interpretation
  custom_labels <- c("Não Significativo: Região estatisticamente não significativa para cluster espacial ou outlier, conforme os parâmetros de análise empregados.", "Hot-Spot Cluster: Região com altas taxas, vizinha de regiões com altas taxas.", "Cold-Spot Cluster: Região com taxas baixas, vizinha de regiões com taxas baixas.", "Outlier Espacial: Região com baixas taxas, vizinha de regiões com taxas altas.", "Outlier Espacial: Região com baixas taxas, vizinha de regiões com taxas altas.")

  # Define a palette for the LISA cluster categories (from 0 to 4)
  lisa_colors <- c("#F0F0F0", "#FF0000", "#0000FF", "#9e9ac8", "#f768a1")

  # Observe the slider input and toggle layers based on selected year
  observeEvent(input$year_slider, {
    selected_year <- as.character(input$year_slider)
    year_column <- paste0(input$variable, "_", selected_year)

    # Get all precomputed layers (spatial data)
    leaflet_layers_list <- leaflet_layers()

    # Show the corresponding layer for the selected year and hide others
    if (!is.null(leaflet_layers_list) && year_column %in% names(leaflet_layers_list)) {

      # Get the spatial data for the selected year
      spatial_data <- leaflet_layers_list[[year_column]]

      # Create a dynamic title for the legend based on user selection
      legend_title <- switch(input$variable,
                             "DENV" = "Taxa de incidência de dengue por 100.000, ano:",
                             "ZIKV" = "Taxa de incidência de zika virus por 100.000, ano:",
                             "PM" = "Concentração de material particulado fino na atmosfera, ano:")

      # Update the map with polygons and a custom label for each polygon
      leafletProxy("lisa_map") %>%
        hideGroup(setdiff(names(leaflet_layers_list), year_column)) %>%
        showGroup(year_column) %>%
        clearControls() %>%  # Clear the previous legend
        addLegend("bottomright",
                  colors = lisa_colors,  # Use the fixed color palette
                  labels = custom_labels,  # Custom text for each color
                  title = paste(legend_title, selected_year))


    }
  })
}
