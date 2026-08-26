library(shiny)
library(shinythemes)
library(randomForest)

# 加载 RF 模型
RF_model <- readRDS("rf_model_v2.rds")

# 基因列表
gene_names <- c("MYD88", "PIM1", "CD79B", "GNA13", "IRF4", "DTX1", "KMT2D", "B2M")

ui <- fluidPage(
  theme = shinytheme("flatly"),
  
  # 外层背景保持全宽
  tags$div(style = "width: 100%; display: flex; justify-content: center;",
           
           # 内层内容区与图片同宽
           tags$div(
             style = "
        max-width: 60%;
        min-width: 450px;
        margin: 0 auto;
      ",
             
             # 图片
             tags$div(
               style = "text-align: center; margin-bottom: 20px;",
               tags$img(
                 src = "PCNSL_pic.png",
                 style = "max-width: 100%; height:auto; display: block; margin: auto;"
               )
             ),
             
             # 标题和正文
             titlePanel("N8-RF-PCNSL — A PANEL FOR BIOPSY-FREE DIAGNOSIS OF PRIMARY CENTRAL NERVOUS SYSTEM LYMPHOMA"),
             tags$p("N8-RF-PCNSL provides biopsy-free diagnostic support for primary central nervous system lymphoma (PCNSL) through CSF ctDNA analysis. The model includes only eight mutational hotspot genes."),
             tags$p("All variables are binary: each hotspot gene is entered as mutated or wild type. CSF IL-10 is dichotomized using a 5 pg/mL cutoff. IL-10 input is optional, but providing it will improve diagnostic accuracy."),
             tags$p(em("Disclaimer: This tool has not been validated in prospective clinical trials and is provided for research purposes only. Do not use it for clinical diagnosis or treatment decisions.")),
             br(),
             
             # Shiny 布局保持不变
             sidebarLayout(
               sidebarPanel(
                 h4("Select Mutated Genes"),
                 checkboxGroupInput("mutated_genes", NULL, choices = gene_names),
                 h4("Optional: CSF IL-10 Result (cutoff = 5 pg/mL)"),
                 radioButtons("il10", NULL, choices = c("Not Selected" = "none", "< 5 pg/mL (Negative)" = "Negative", "≥ 5 pg/mL (Positive)" = "Positive"), selected = "none"),
                 actionButton("predict_btn", "Run Prediction", class = "btn btn-primary"),
                 width = 4
               ),
               mainPanel(
                 h3("Prediction Result"),
                 verbatimTextOutput("prediction_text"),
                 width = 8
               )
             )
           )
  )
)


# 服务器端逻辑
server <- function(input, output) {
  observeEvent(input$predict_btn, {
    gene_input <- as.numeric(gene_names %in% input$mutated_genes)
    names(gene_input) <- gene_names
    input_df <- as.data.frame(t(gene_input))
    
    pred_prob <- predict(RF_model, newdata = input_df, type = "prob")
    pred_class <- colnames(pred_prob)[apply(pred_prob, 1, which.max)]
    pred_prob_value <- round(pred_prob[1, "PCNSL"] * 100, 2) #预测可能性
    rf_result <- ifelse(pred_class == "GBM", "Not PCNSL", "PCNSL") #预测结果
    
    il10_result <- input$il10
    combined_result <- "Not Available"
    
    if (rf_result == "PCNSL" || il10_result == "Positive") {
      combined_result <- "PCNSL"
    } else if (rf_result == "Not PCNSL" && il10_result == "Negative") {
      combined_result <- "Not PCNSL"
    }
    
    output$prediction_text <- renderText({
      lines <- c(
        paste("Predicted by N8-RF-PCNSL:", rf_result),
        paste("Prediction Probability of PCNSL:", paste0(pred_prob_value, "%"))
      )
      if (il10_result != "none") {
        lines <- c(lines, paste("CSF IL-10:", il10_result))
        lines <- c(lines, paste("Combined Interpretation (N8-RF & IL-10):", combined_result))
      }
      paste(lines, collapse = "\n")
    })
  })
}

shinyApp(ui = ui, server = server)
