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
      actionButton("run", "Run ATLAS")
    ),
    mainPanel(
      tabsetPanel(
        tabPanel("Validity", tableOutput("validity")),
        tabPanel("Daily indices", tableOutput("daily")),
        tabPanel("Epoch preview", tableOutput("epoch"))
      )
    )
  )
)

server <- function(input, output, session) {
  res <- eventReactive(input$run, {
    req(input$metric_file)
    atlas_run(
      input_path = input$metric_file$datapath,
      input_mode = "metric_panel",
      reference_file = input$reference_file,
      output_dir = "outputs",
      day_tz = input$day_tz
    )
  })

  output$validity <- renderTable({ res()$validity })
  output$daily <- renderTable({ head(res()$day, 20) })
  output$epoch <- renderTable({ head(res()$epoch, 20) })
}

shinyApp(ui, server)
