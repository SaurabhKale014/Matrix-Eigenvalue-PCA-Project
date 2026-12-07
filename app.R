# ==============================================================================
# Project: Matrix Eigenvalue Analysis and Principal Component Analysis (PCA)
# Technology: R, Shiny, Base R Matrix Operations, ggplot2
# ==============================================================================

library(shiny)
library(ggplot2)

# ------------------------------------------------------------------------------
# Helper Functions
# ------------------------------------------------------------------------------

# Parse a multi-line text input into a numeric matrix and validate it
parse_square_matrix <- function(input_text) {
  if (is.null(input_text) || trimws(input_text) == "") {
    return(list(valid = FALSE, message = "Error: Matrix input cannot be empty."))
  }

  # Split text into non-empty lines
  lines <- unlist(strsplit(input_text, "\n"))
  lines <- trimws(lines)
  lines <- lines[lines != ""]

  if (length(lines) == 0) {
    return(list(valid = FALSE, message = "Error: Please enter at least one row."))
  }

  # Parse each row by commas, semicolons, or whitespace
  parsed_rows <- lapply(lines, function(line) {
    tokens <- unlist(strsplit(line, "[,;\\s]+"))
    tokens[tokens != ""]
  })

  # Check that every row has the same number of columns
  row_lengths <- sapply(parsed_rows, length)
  if (length(unique(row_lengths)) != 1) {
    return(list(
      valid = FALSE,
      message = "Error: All rows must have the same number of elements."
    ))
  }

  n_rows <- length(parsed_rows)
  n_cols <- row_lengths[1]

  # Validate that the matrix is square
  if (n_rows != n_cols) {
    return(list(
      valid = FALSE,
      message = paste0(
        "Error: Matrix must be square. You entered a ",
        n_rows, " x ", n_cols, " matrix."
      )
    ))
  }

  # Convert tokens to numeric values and check for invalid entries
  flat_tokens <- unlist(parsed_rows)
  numeric_vals <- suppressWarnings(as.numeric(flat_tokens))

  if (any(is.na(numeric_vals)) || any(is.nan(numeric_vals)) || any(is.infinite(numeric_vals))) {
    return(list(
      valid = FALSE,
      message = "Error: Matrix must contain only valid finite numeric values."
    ))
  }

  # Construct matrix row-wise
  mat <- matrix(numeric_vals, nrow = n_rows, ncol = n_cols, byrow = TRUE)
  return(list(valid = TRUE, matrix = mat, message = "Valid square matrix."))
}

# Format real or complex numbers cleanly for display in tables
format_values <- function(x, digits = 4) {
  if (is.complex(x)) {
    # If imaginary parts are essentially zero, display as real numbers
    if (all(abs(Im(x)) < 1e-9)) {
      return(round(Re(x), digits))
    }
    return(sapply(x, function(val) {
      re_part <- round(Re(val), digits)
      im_part <- round(Im(val), digits)
      if (im_part >= 0) {
        paste0(re_part, " + ", im_part, "i")
      } else {
        paste0(re_part, " - ", abs(im_part), "i")
      }
    }))
  }
  return(round(x, digits))
}

# Convert a matrix into a formatted data.frame with Row/Col labels for tableOutput
matrix_to_df <- function(mat, prefix_row = "Row", prefix_col = "Col", digits = 4) {
  formatted <- matrix(
    format_values(as.vector(mat), digits = digits),
    nrow = nrow(mat),
    ncol = ncol(mat)
  )
  df <- as.data.frame(formatted, stringsAsFactors = FALSE)
  if (is.null(rownames(mat))) {
    rownames(df) <- paste0(prefix_row, " ", seq_len(nrow(mat)))
  } else {
    rownames(df) <- rownames(mat)
  }
  if (is.null(colnames(mat))) {
    colnames(df) <- paste0(prefix_col, " ", seq_len(ncol(mat)))
  } else {
    colnames(df) <- colnames(mat)
  }
  return(df)
}

# ------------------------------------------------------------------------------
# User Interface (UI)
# ------------------------------------------------------------------------------

ui <- fluidPage(
  tags$head(
    tags$style(HTML("
      body {
        background-color: #f7f9fc;
        font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
      }
      .header-banner {
        background: linear-gradient(135deg, #1b365d, #2c5282);
        color: #ffffff;
        padding: 20px 25px;
        border-radius: 8px;
        margin-top: 15px;
        margin-bottom: 20px;
        box-shadow: 0 2px 6px rgba(0,0,0,0.12);
      }
      .header-banner h2 {
        margin-top: 0;
        font-weight: 600;
      }
      .header-banner p {
        margin-bottom: 0;
        opacity: 0.92;
      }
      .card-box {
        background-color: #ffffff;
        border: 1px solid #e2e8f0;
        border-radius: 8px;
        padding: 18px;
        margin-bottom: 18px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.05);
      }
      .status-success {
        background-color: #e6fffa;
        border-left: 4px solid #2c7a7b;
        color: #234e52;
        padding: 10px 14px;
        border-radius: 4px;
        margin-bottom: 15px;
        font-weight: 500;
      }
      .status-error {
        background-color: #fff5f5;
        border-left: 4px solid #c53030;
        color: #742a2a;
        padding: 10px 14px;
        border-radius: 4px;
        margin-bottom: 15px;
        font-weight: 500;
      }
      .status-warning {
        background-color: #fefcbf;
        border-left: 4px solid #b7791f;
        color: #744210;
        padding: 10px 14px;
        border-radius: 4px;
        margin-bottom: 15px;
        font-weight: 500;
      }
    "))
  ),

  # Project Header
  div(
    class = "header-banner",
    h2("Matrix Eigenvalue Analysis and Principal Component Analysis (PCA)"),
    p("Master's Of Computer Science (1st Year) Mini-Project | Built with R, Shiny, Base R Matrix Algebra & ggplot2")
  ),

  # Main Navigation Tabs
  tabsetPanel(
    id = "main_tabs",
    type = "tabs",

    # ==========================================================================
    # TAB 1: EIGENVALUE AND EIGENVECTOR CALCULATOR
    # ==========================================================================
    tabPanel(
      title = "Eigenvalue Calculator",
      br(),
      sidebarLayout(
        sidebarPanel(
          class = "card-box",
          h4("Input Square Matrix (A)"),
          p("Enter one row per line. Separate numbers with commas or spaces."),
          textAreaInput(
            inputId = "eig_matrix_input",
            label = "Matrix A:",
            value = "4, 1, 0\n1, 4, 1\n0, 1, 4",
            rows = 6
          ),
          actionButton("eig_sample_btn", "Load Sample Matrix", class = "btn-default"),
          tags$span(" "),
          actionButton("eig_calc_btn", "Calculate Eigenvalues", class = "btn-primary")
        ),
        mainPanel(
          uiOutput("eig_status_ui"),
          div(
            class = "card-box",
            h4("Original Matrix (A)"),
            tableOutput("eig_original_table")
          ),
          fluidRow(
            column(
              width = 5,
              div(
                class = "card-box",
                h4("Eigenvalues (λ)"),
                tableOutput("eig_values_table")
              )
            ),
            column(
              width = 7,
              div(
                class = "card-box",
                h4("Eigenvectors Matrix (Columns = vᵢ)"),
                tableOutput("eig_vectors_table")
              )
            )
          ),
          div(
            class = "card-box",
            h4("Verification of Eigenvalue Equation (Av = λv)"),
            p("Checks whether ||Av - λv|| is within numerical tolerance (1e-6) for each eigenpair."),
            tableOutput("eig_verify_table")
          )
        )
      )
    ),

    # ==========================================================================
    # TAB 2: MATRIX DIAGONALIZATION
    # ==========================================================================
    tabPanel(
      title = "Matrix Diagonalization",
      br(),
      sidebarLayout(
        sidebarPanel(
          class = "card-box",
          h4("Input Square Matrix (A)"),
          p("Diagonalization decomposes A into P D P⁻¹ where D is diagonal and P contains eigenvectors."),
          textAreaInput(
            inputId = "diag_matrix_input",
            label = "Matrix A:",
            value = "4, 1\n2, 3",
            rows = 6
          ),
          actionButton("diag_sample_btn", "Sample (Diagonalizable)", class = "btn-default"),
          br(), br(),
          actionButton("diag_non_sample_btn", "Sample (Non-Diagonalizable)", class = "btn-warning"),
          br(), br(),
          actionButton("diag_calc_btn", "Diagonalize Matrix", class = "btn-primary")
        ),
        mainPanel(
          uiOutput("diag_status_ui"),
          fluidRow(
            column(
              width = 6,
              div(
                class = "card-box",
                h4("Original Matrix (A)"),
                tableOutput("diag_original_table")
              )
            ),
            column(
              width = 6,
              div(
                class = "card-box",
                h4("Reconstructed Matrix (P D P⁻¹)"),
                tableOutput("diag_reconstructed_table")
              )
            )
          ),
          fluidRow(
            column(
              width = 4,
              div(
                class = "card-box",
                h4("Eigenvector Matrix (P)"),
                tableOutput("diag_p_table")
              )
            ),
            column(
              width = 4,
              div(
                class = "card-box",
                h4("Diagonal Matrix (D)"),
                tableOutput("diag_d_table")
              )
            ),
            column(
              width = 4,
              div(
                class = "card-box",
                h4("Inverse Matrix (P⁻¹)"),
                tableOutput("diag_pinv_table")
              )
            )
          )
        )
      )
    ),

    # ==========================================================================
    # TAB 3: PRINCIPAL COMPONENT ANALYSIS (PCA)
    # ==========================================================================
    tabPanel(
      title = "PCA & Dimension Reduction",
      br(),
      sidebarLayout(
        sidebarPanel(
          class = "card-box",
          h4("Dataset Selection"),
          radioButtons(
            inputId = "pca_data_source",
            label = "Choose Data Source:",
            choices = c(
              "Sample Dataset (sample_data.csv)" = "sample",
              "Upload CSV File" = "upload"
            ),
            selected = "sample"
          ),
          conditionalPanel(
            condition = "input.pca_data_source == 'upload'",
            fileInput(
              inputId = "pca_file_upload",
              label = "Upload CSV File (Numeric Columns)",
              accept = c(".csv", "text/csv")
            )
          ),
          hr(),
          h4("Dimension Reduction Settings"),
          uiOutput("pca_k_slider_ui"),
          actionButton("pca_calc_btn", "Run PCA", class = "btn-primary")
        ),
        mainPanel(
          uiOutput("pca_status_ui"),
          fluidRow(
            column(
              width = 6,
              div(
                class = "card-box",
                h4("Dataset Dimensions"),
                tableOutput("pca_dims_table")
              )
            ),
            column(
              width = 6,
              div(
                class = "card-box",
                h4("Explained Variance Summary"),
                tableOutput("pca_variance_table")
              )
            )
          ),
          div(
            class = "card-box",
            h4("Sample Covariance Matrix"),
            tableOutput("pca_cov_table")
          ),
          div(
            class = "card-box",
            h4("Eigenvectors (Principal Component Loadings)"),
            tableOutput("pca_loadings_table")
          ),
          div(
            class = "card-box",
            h4("PCA Scatter Plot (When 2 Components Are Selected)"),
            uiOutput("pca_plot_message"),
            plotOutput("pca_scatter_plot", height = "400px")
          ),
          div(
            class = "card-box",
            h4("Transformed (Reduced-Dimensional) Data"),
            tableOutput("pca_transformed_table")
          )
        )
      )
    ),

    # ==========================================================================
    # TAB 4: ABOUT / PROJECT INFORMATION
    # ==========================================================================
    tabPanel(
      title = "About Project",
      br(),
      div(
        class = "card-box",
        h3("Project Information"),
        p(strong("Title: "), "Matrix Eigenvalue Analysis and Principal Component Analysis (PCA) Using R"),
        p(strong("Level: "), "Master's Of Computer Science (1st Year) Academic Mini-Project"),
        p(strong("Technologies Used: "), "R, Shiny, Base R Matrix Algebra (eigen, cov, solve, scale), ggplot2"),
        hr(),
        h4("Modules Overview"),
        tags$ul(
          tags$li(strong("Module 1 - Eigenvalue & Eigenvector Calculator: "),
                  "Computes eigenvalues and eigenvectors for any valid square matrix and verifies the fundamental equation Av = λv."),
          tags$li(strong("Module 2 - Matrix Diagonalization: "),
                  "Constructs P and D, computes P⁻¹ when P is invertible, verifies A = PDP⁻¹, and detects non-diagonalizable (defective) matrices."),
          tags$li(strong("Module 3 - Principal Component Analysis (PCA): "),
                  "Performs covariance-based PCA on sample or uploaded CSV data, sorts principal components by descending eigenvalue, computes explained variance, reduces dimensions, and plots a 2D PCA scatter plot.")
        )
      )
    )
  )
)

# ------------------------------------------------------------------------------
# Server Logic
# ------------------------------------------------------------------------------

server <- function(input, output, session) {

  # ============================================================================
  # MODULE 1: EIGENVALUE AND EIGENVECTOR CALCULATOR
  # ============================================================================

  observeEvent(input$eig_sample_btn, {
    updateTextAreaInput(
      session,
      "eig_matrix_input",
      value = "4, 1, 0\n1, 4, 1\n0, 1, 4"
    )
  })

  eig_result <- eventReactive(input$eig_calc_btn, {
    parsed <- parse_square_matrix(input$eig_matrix_input)
    if (!parsed$valid) {
      return(list(valid = FALSE, message = parsed$message))
    }

    A <- parsed$matrix
    eig <- eigen(A)
    n <- nrow(A)
    tol <- 1e-6

    # Verify Av = lambda * v for each eigenpair
    verify_rows <- lapply(seq_len(n), function(i) {
      lambda_i <- eig$values[i]
      v_i <- eig$vectors[, i, drop = FALSE]
      Av <- A %*% v_i
      lv <- lambda_i * v_i
      max_err <- max(Mod(Av - lv))
      data.frame(
        Eigenpair = paste0("Pair ", i),
        Eigenvalue = format_values(lambda_i, digits = 4),
        Max_Error = formatC(max_err, format = "e", digits = 3),
        Status = ifelse(max_err < tol, "Verified", "Failed"),
        stringsAsFactors = FALSE
      )
    })

    verify_df <- do.call(rbind, verify_rows)
    all_verified <- all(verify_df$Status == "Verified")

    list(
      valid = TRUE,
      A = A,
      values = eig$values,
      vectors = eig$vectors,
      verify_df = verify_df,
      all_verified = all_verified,
      message = ifelse(
        all_verified,
        "Success: Eigenvalues and eigenvectors computed and Av = λv verified.",
        "Warning: Eigenvalues computed, but verification exceeded tolerance."
      )
    )
  }, ignoreNULL = FALSE)

  output$eig_status_ui <- renderUI({
    res <- eig_result()
    if (!res$valid) {
      div(class = "status-error", res$message)
    } else if (res$all_verified) {
      div(class = "status-success", res$message)
    } else {
      div(class = "status-warning", res$message)
    }
  })

  output$eig_original_table <- renderTable({
    res <- eig_result()
    req(res$valid)
    matrix_to_df(res$A, "Row", "Col")
  }, rownames = TRUE)

  output$eig_values_table <- renderTable({
    res <- eig_result()
    req(res$valid)
    data.frame(
      Index = paste0("λ", seq_along(res$values)),
      Eigenvalue = format_values(res$values, digits = 4),
      stringsAsFactors = FALSE
    )
  })

  output$eig_vectors_table <- renderTable({
    res <- eig_result()
    req(res$valid)
    matrix_to_df(res$vectors, "Row", "v")
  }, rownames = TRUE)

  output$eig_verify_table <- renderTable({
    res <- eig_result()
    req(res$valid)
    res$verify_df
  })

  # ============================================================================
  # MODULE 2: MATRIX DIAGONALIZATION
  # ============================================================================

  observeEvent(input$diag_sample_btn, {
    updateTextAreaInput(
      session,
      "diag_matrix_input",
      value = "4, 1\n2, 3"
    )
  })

  observeEvent(input$diag_non_sample_btn, {
    updateTextAreaInput(
      session,
      "diag_matrix_input",
      value = "2, 1\n0, 2"
    )
  })

  diag_result <- eventReactive(input$diag_calc_btn, {
    parsed <- parse_square_matrix(input$diag_matrix_input)
    if (!parsed$valid) {
      return(list(valid = FALSE, message = parsed$message))
    }

    A <- parsed$matrix
    n <- nrow(A)
    eig <- eigen(A)
    P <- eig$vectors
    D <- diag(eig$values, nrow = n, ncol = n)

    # Check if P is invertible using smallest singular value
    min_sv <- min(svd(P)$d)
    if (min_sv < 1e-8) {
      return(list(
        valid = TRUE,
        diagonalizable = FALSE,
        A = A,
        P = P,
        D = D,
        message = "Matrix is NOT diagonalizable: Eigenvector matrix P is singular (linearly dependent eigenvectors)."
      ))
    }

    P_inv <- tryCatch(solve(P), error = function(e) NULL)
    if (is.null(P_inv)) {
      return(list(
        valid = TRUE,
        diagonalizable = FALSE,
        A = A,
        P = P,
        D = D,
        message = "Matrix is NOT diagonalizable: P inverse could not be computed."
      ))
    }

    A_reconstructed <- P %*% D %*% P_inv
    max_error <- max(Mod(A - A_reconstructed))
    tol <- 1e-6
    verified <- max_error < tol

    list(
      valid = TRUE,
      diagonalizable = TRUE,
      A = A,
      P = P,
      D = D,
      P_inv = P_inv,
      A_reconstructed = A_reconstructed,
      max_error = max_error,
      verified = verified,
      message = ifelse(
        verified,
        paste0("Success: Matrix is diagonalizable and A = PDP⁻¹ verified (Max Error: ",
               formatC(max_error, format = "e", digits = 3), ")."),
        paste0("Warning: Reconstruction error (",
               formatC(max_error, format = "e", digits = 3), ") exceeded tolerance.")
      )
    )
  }, ignoreNULL = FALSE)

  output$diag_status_ui <- renderUI({
    res <- diag_result()
    if (!res$valid) {
      div(class = "status-error", res$message)
    } else if (!res$diagonalizable) {
      div(class = "status-warning", res$message)
    } else if (res$verified) {
      div(class = "status-success", res$message)
    } else {
      div(class = "status-warning", res$message)
    }
  })

  output$diag_original_table <- renderTable({
    res <- diag_result()
    req(res$valid)
    matrix_to_df(res$A, "Row", "Col")
  }, rownames = TRUE)

  output$diag_p_table <- renderTable({
    res <- diag_result()
    req(res$valid)
    matrix_to_df(res$P, "Row", "v")
  }, rownames = TRUE)

  output$diag_d_table <- renderTable({
    res <- diag_result()
    req(res$valid)
    matrix_to_df(res$D, "Row", "Col")
  }, rownames = TRUE)

  output$diag_pinv_table <- renderTable({
    res <- diag_result()
    req(res$valid)
    if (!res$diagonalizable) {
      return(data.frame(Message = "Not Invertible"))
    }
    matrix_to_df(res$P_inv, "Row", "Col")
  }, rownames = TRUE)

  output$diag_reconstructed_table <- renderTable({
    res <- diag_result()
    req(res$valid)
    if (!res$diagonalizable) {
      return(data.frame(Message = "Cannot Reconstruct (Non-Diagonalizable)"))
    }
    matrix_to_df(res$A_reconstructed, "Row", "Col")
  }, rownames = TRUE)

  # ============================================================================
  # MODULE 3: PRINCIPAL COMPONENT ANALYSIS (PCA)
  # ============================================================================

  # Reactive loader for raw dataset
  raw_pca_data <- reactive({
    if (input$pca_data_source == "sample") {
      if (!file.exists("sample_data.csv")) {
        return(list(valid = FALSE, message = "Error: sample_data.csv not found in project folder."))
      }
      df <- read.csv("sample_data.csv", stringsAsFactors = FALSE)
      return(list(valid = TRUE, data = df))
    } else {
      req(input$pca_file_upload)
      df <- tryCatch(
        read.csv(input$pca_file_upload$datapath, stringsAsFactors = FALSE),
        error = function(e) NULL
      )
      if (is.null(df)) {
        return(list(valid = FALSE, message = "Error: Could not read the uploaded CSV file."))
      }
      return(list(valid = TRUE, data = df))
    }
  })

  # Dynamic slider for number of principal components
  output$pca_k_slider_ui <- renderUI({
    raw <- raw_pca_data()
    if (!raw$valid) {
      return(NULL)
    }
    df <- raw$data
    num_cols <- sapply(df, is.numeric)
    n_num <- sum(num_cols)
    if (n_num < 2) {
      return(p("Need at least 2 numeric columns for PCA."))
    }
    sliderInput(
      inputId = "pca_num_components",
      label = "Number of Principal Components (k):",
      min = 1,
      max = n_num,
      value = min(2, n_num),
      step = 1
    )
  })

  pca_result <- eventReactive(list(input$pca_calc_btn, input$pca_data_source, input$pca_file_upload, input$pca_num_components), {
    raw <- raw_pca_data()
    if (!raw$valid) {
      return(list(valid = FALSE, message = raw$message))
    }

    df <- raw$data
    if (nrow(df) < 2) {
      return(list(valid = FALSE, message = "Error: Dataset must have at least 2 rows."))
    }

    # Validate numeric columns
    is_num <- sapply(df, is.numeric)
    if (sum(is_num) < 2) {
      return(list(valid = FALSE, message = "Error: Dataset must contain at least 2 numeric columns."))
    }

    non_num_cols <- names(df)[!is_num]
    X_df <- df[, is_num, drop = FALSE]

    # Validate missing values
    if (any(is.na(X_df))) {
      return(list(
        valid = FALSE,
        message = "Error: Dataset contains missing values (NA) in numeric columns. Please clean the CSV and re-upload."
      ))
    }

    X <- as.matrix(X_df)
    k <- ifelse(is.null(input$pca_num_components), min(2, ncol(X)), input$pca_num_components)
    k <- max(1, min(k, ncol(X)))

    # Step 1: Center the data (mean = 0)
    X_centered <- scale(X, center = TRUE, scale = FALSE)

    # Step 2: Sample covariance matrix
    cov_mat <- cov(X)

    # Step 3: Eigenvalues and eigenvectors of covariance matrix
    eig <- eigen(cov_mat)

    # Step 4: Sort principal components by descending eigenvalue
    ord <- order(eig$values, decreasing = TRUE)
    eigenvalues <- eig$values[ord]
    eigenvectors <- eig$vectors[, ord, drop = FALSE]

    rownames(eigenvectors) <- colnames(X)
    colnames(eigenvectors) <- paste0("PC", seq_len(ncol(X)))

    # Step 5: Explained variance and cumulative explained variance
    total_var <- sum(eigenvalues)
    explained_ratio <- eigenvalues / total_var
    cum_ratio <- cumsum(explained_ratio)

    variance_df <- data.frame(
      Component = paste0("PC", seq_len(ncol(X))),
      Eigenvalue = round(eigenvalues, 4),
      Explained_Variance_Pct = round(explained_ratio * 100, 2),
      Cumulative_Variance_Pct = round(cum_ratio * 100, 2),
      stringsAsFactors = FALSE
    )

    # Step 6: Project centered data onto top k principal components
    W <- eigenvectors[, seq_len(k), drop = FALSE]
    transformed_mat <- X_centered %*% W
    colnames(transformed_mat) <- paste0("PC", seq_len(k))
    transformed_df <- as.data.frame(round(transformed_mat, 4))

    note_msg <- if (length(non_num_cols) > 0) {
      paste0(" (Excluded non-numeric columns: ", paste(non_num_cols, collapse = ", "), ")")
    } else {
      ""
    }

    list(
      valid = TRUE,
      n_rows = nrow(X),
      n_cols = ncol(X),
      k = k,
      cov_mat = cov_mat,
      variance_df = variance_df,
      eigenvectors = eigenvectors,
      transformed_df = transformed_df,
      explained_pct = round(explained_ratio * 100, 2),
      message = paste0("Success: Covariance-based PCA completed with ", k, " principal component(s).", note_msg)
    )
  })

  output$pca_status_ui <- renderUI({
    res <- pca_result()
    if (!res$valid) {
      div(class = "status-error", res$message)
    } else {
      div(class = "status-success", res$message)
    }
  })

  output$pca_dims_table <- renderTable({
    res <- pca_result()
    req(res$valid)
    data.frame(
      Metric = c("Original Dimensions (Rows x Features)", "Reduced Dimensions (Rows x PCs)"),
      Value = c(
        paste0(res$n_rows, " x ", res$n_cols),
        paste0(res$n_rows, " x ", res$k)
      ),
      stringsAsFactors = FALSE
    )
  })

  output$pca_variance_table <- renderTable({
    res <- pca_result()
    req(res$valid)
    res$variance_df
  })

  output$pca_cov_table <- renderTable({
    res <- pca_result()
    req(res$valid)
    round(res$cov_mat, 4)
  }, rownames = TRUE)

  output$pca_loadings_table <- renderTable({
    res <- pca_result()
    req(res$valid)
    round(res$eigenvectors, 4)
  }, rownames = TRUE)

  output$pca_transformed_table <- renderTable({
    res <- pca_result()
    req(res$valid)
    res$transformed_df
  }, rownames = TRUE)

  output$pca_plot_message <- renderUI({
    res <- pca_result()
    req(res$valid)
    if (res$k != 2) {
      div(
        class = "status-warning",
        "Select exactly 2 principal components to display the 2D PCA scatter plot."
      )
    }
  })

  output$pca_scatter_plot <- renderPlot({
    res <- pca_result()
    req(res$valid)
    req(res$k == 2)

    plot_df <- res$transformed_df
    plot_df$Observation <- seq_len(nrow(plot_df))

    ggplot(plot_df, aes(x = PC1, y = PC2)) +
      geom_point(color = "#2c5282", size = 3.5, alpha = 0.85) +
      geom_hline(yintercept = 0, linetype = "dashed", color = "gray60") +
      geom_vline(xintercept = 0, linetype = "dashed", color = "gray60") +
      labs(
        title = "PCA Scatter Plot (PC1 vs PC2)",
        x = paste0("PC1 (", res$explained_pct[1], "% Variance Explained)"),
        y = paste0("PC2 (", res$explained_pct[2], "% Variance Explained)")
      ) +
      theme_minimal(base_size = 13) +
      theme(
        plot.title = element_text(face = "bold", color = "#1b365d")
      )
  })
}

# ------------------------------------------------------------------------------
# Launch Shiny Application
# ------------------------------------------------------------------------------
shinyApp(ui = ui, server = server)
