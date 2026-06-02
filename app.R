library(shiny)
library(data.table)

for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

ui <- fluidPage(
  titlePanel("ATLAS Alpha"),
  sidebarLayout(
    sidebarPanel(
      fileInput("metric_file", "Metric panel CSV"),
      textInput("reference_file", "Reference CSV", "inst/extdata/atlas_reference_wrist_60s.csv"),
      textInput("day_tz", "Day timezone", "America/Chicago"),
      checkboxInput("run_sleep_rest", "Run sleep/rest alpha module", TRUE),
      checkboxInput("run_motif", "Run motif alpha module", TRUE),
      checkboxInput("run_fragmentation", "Run fragmentation alpha module", TRUE),
      actionButton("run", "Run ATLAS")
    ),
    mainPanel(
      tabsetPanel(
        tabPanel("Validity", tableOutput("validity")),
        tabPanel("Daily indices", tableOutput("daily")),
        tabPanel("Sleep/rest", tableOutput("sleep")),
        tabPanel("Epoch preview", tableOutput("epoch"))
      )
    )
  )
)

server <- function(input, output, session) {
  res <- eventReactive(input$run, {
    req(input$metric_file)
    atlas_run(
      input_mode = "metric_panel",
      input_path = input$metric_file$datapath,
      reference_file = input$reference_file,
      output_dir = "outputs/shiny_run",
      day_tz = input$day_tz,
      run_sleep_rest = input$run_sleep_rest,
      run_motif = input$run_motif,
      run_fragmentation = input$run_fragmentation
    )
  })

  output$validity <- renderTable({ res()$validity })
  output$daily <- renderTable({ head(res()$day, 20) })
  output$sleep <- renderTable({ head(res()$sleep_rest, 20) })
  output$epoch <- renderTable({ head(res()$epoch, 20) })
}

shinyApp(ui, server)
