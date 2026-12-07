# ==============================================================================
# Mathematical Helper Functions (Reused & Adapted from app.R)
# Project: Matrix Eigenvalue Analysis and Principal Component Analysis (PCA)
# ==============================================================================

# Parse a multi-line text input into a numeric square matrix and validate it
parse_square_matrix <- function(input_text) {
  if (is.null(input_text) || !is.character(input_text) || trimws(input_text) == "") {
    return(list(valid = FALSE, message = "Error: Matrix input cannot be empty."))
  }

  lines <- unlist(strsplit(input_text, "\n"))
  lines <- trimws(lines)
  lines <- lines[lines != ""]

  if (length(lines) == 0) {
    return(list(valid = FALSE, message = "Error: Please enter at least one row."))
  }

  parsed_rows <- lapply(lines, function(line) {
    tokens <- unlist(strsplit(line, "[,;\\s]+"))
    tokens[tokens != ""]
  })

  row_lengths <- sapply(parsed_rows, length)
  if (length(unique(row_lengths)) != 1) {
    return(list(
      valid = FALSE,
      message = "Error: All rows must have the same number of elements."
    ))
  }

  n_rows <- length(parsed_rows)
  n_cols <- row_lengths[1]

  if (n_rows != n_cols) {
    return(list(
      valid = FALSE,
      message = paste0(
        "Error: Matrix must be square. You entered a ",
        n_rows, " x ", n_cols, " matrix."
      )
    ))
  }

  flat_tokens <- unlist(parsed_rows)
  numeric_vals <- suppressWarnings(as.numeric(flat_tokens))

  if (any(is.na(numeric_vals)) || any(is.nan(numeric_vals)) || any(is.infinite(numeric_vals))) {
    return(list(
      valid = FALSE,
      message = "Error: Matrix must contain only valid finite numeric values."
    ))
  }

  mat <- matrix(numeric_vals, nrow = n_rows, ncol = n_cols, byrow = TRUE)
  return(list(valid = TRUE, matrix = mat, message = "Valid square matrix."))
}

# Format real or complex numbers cleanly
format_values <- function(x, digits = 4) {
  if (is.complex(x)) {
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

# Convert an R matrix to a JSON-safe 2D list of rows (preserves 2D structure for 1x1)
matrix_to_rows <- function(mat, digits = 4) {
  lapply(seq_len(nrow(mat)), function(i) {
    as.list(format_values(mat[i, ], digits = digits))
  })
}

# ------------------------------------------------------------------------------
# Module 1: Eigenvalues, Eigenvectors, and Av = lambda*v Verification
# ------------------------------------------------------------------------------
compute_eigen_analysis <- function(matrix_text, tol = 1e-6) {
  parsed <- parse_square_matrix(matrix_text)
  if (!parsed$valid) {
    return(list(valid = FALSE, message = parsed$message))
  }

  A <- parsed$matrix
  eig <- eigen(A)
  n <- nrow(A)

  verify_list <- lapply(seq_len(n), function(i) {
    lambda_i <- eig$values[i]
    v_i <- eig$vectors[, i, drop = FALSE]
    Av <- A %*% v_i
    lv <- lambda_i * v_i
    max_err <- max(Mod(Av - lv))
    list(
      eigenpair = paste0("Pair ", i),
      eigenvalue = format_values(lambda_i, digits = 4),
      max_error = formatC(max_err, format = "e", digits = 3),
      numeric_error = max_err,
      status = ifelse(max_err < tol, "Verified", "Failed")
    )
  })

  all_verified <- all(sapply(verify_list, function(item) item$status == "Verified"))

  eigenvalues_list <- lapply(seq_along(eig$values), function(i) {
    list(
      index = paste0("λ", i),
      value = format_values(eig$values[i], digits = 4)
    )
  })

  list(
    valid = TRUE,
    dimension = n,
    original_matrix = matrix_to_rows(A),
    eigenvalues = eigenvalues_list,
    eigenvectors = matrix_to_rows(eig$vectors),
    verification = verify_list,
    all_verified = all_verified,
    message = ifelse(
      all_verified,
      "Success: Eigenvalues and eigenvectors computed and Av = λv verified.",
      "Warning: Eigenvalues computed, but verification exceeded tolerance."
    )
  )
}

# ------------------------------------------------------------------------------
# Module 2: Matrix Diagonalization & Matrix Inverse
# ------------------------------------------------------------------------------
compute_matrix_inverse <- function(matrix_text, tol = 1e-8) {
  parsed <- parse_square_matrix(matrix_text)
  if (!parsed$valid) {
    return(list(valid = FALSE, message = parsed$message))
  }

  A <- parsed$matrix
  min_sv <- min(svd(A)$d)
  if (min_sv < tol) {
    return(list(
      valid = TRUE,
      invertible = FALSE,
      original_matrix = matrix_to_rows(A),
      message = "Matrix is singular and cannot be inverted."
    ))
  }

  A_inv <- tryCatch(solve(A), error = function(e) NULL)
  if (is.null(A_inv)) {
    return(list(
      valid = TRUE,
      invertible = FALSE,
      original_matrix = matrix_to_rows(A),
      message = "Matrix inverse could not be computed."
    ))
  }

  list(
    valid = TRUE,
    invertible = TRUE,
    original_matrix = matrix_to_rows(A),
    inverse_matrix = matrix_to_rows(A_inv),
    message = "Success: Matrix inverse computed."
  )
}

compute_diagonalization <- function(matrix_text, tol = 1e-6) {
  parsed <- parse_square_matrix(matrix_text)
  if (!parsed$valid) {
    return(list(valid = FALSE, message = parsed$message))
  }

  A <- parsed$matrix
  n <- nrow(A)
  eig <- eigen(A)
  P <- eig$vectors
  D <- diag(eig$values, nrow = n, ncol = n)

  min_sv <- min(svd(P)$d)
  if (min_sv < 1e-8) {
    return(list(
      valid = TRUE,
      diagonalizable = FALSE,
      original_matrix = matrix_to_rows(A),
      P = matrix_to_rows(P),
      D = matrix_to_rows(D),
      P_inv = NULL,
      reconstructed_matrix = NULL,
      max_error = NULL,
      verified = FALSE,
      message = "Matrix is NOT diagonalizable: Eigenvector matrix P is singular (linearly dependent eigenvectors)."
    ))
  }

  P_inv <- tryCatch(solve(P), error = function(e) NULL)
  if (is.null(P_inv)) {
    return(list(
      valid = TRUE,
      diagonalizable = FALSE,
      original_matrix = matrix_to_rows(A),
      P = matrix_to_rows(P),
      D = matrix_to_rows(D),
      P_inv = NULL,
      reconstructed_matrix = NULL,
      max_error = NULL,
      verified = FALSE,
      message = "Matrix is NOT diagonalizable: P inverse could not be computed."
    ))
  }

  A_reconstructed <- P %*% D %*% P_inv
  max_error <- max(Mod(A - A_reconstructed))
  verified <- max_error < tol

  list(
    valid = TRUE,
    diagonalizable = TRUE,
    original_matrix = matrix_to_rows(A),
    P = matrix_to_rows(P),
    D = matrix_to_rows(D),
    P_inv = matrix_to_rows(P_inv),
    reconstructed_matrix = matrix_to_rows(A_reconstructed),
    max_error = formatC(max_error, format = "e", digits = 3),
    verified = verified,
    message = ifelse(
      verified,
      paste0("Success: Matrix is diagonalizable and A = PDP⁻¹ verified (Max Error: ",
             formatC(max_error, format = "e", digits = 3), ")."),
      paste0("Warning: Reconstruction error (",
             formatC(max_error, format = "e", digits = 3), ") exceeded tolerance.")
    )
  )
}

# ------------------------------------------------------------------------------
# Module 3: CSV Validation and Covariance-Based PCA
# ------------------------------------------------------------------------------
load_and_validate_csv <- function(source = "sample", csv_content = NULL) {
  df <- NULL
  if (identical(source, "sample")) {
    sample_path <- if (file.exists("../sample_data.csv")) {
      "../sample_data.csv"
    } else if (file.exists("sample_data.csv")) {
      "sample_data.csv"
    } else {
      NULL
    }
    if (is.null(sample_path)) {
      return(list(valid = FALSE, message = "Error: sample_data.csv not found on server."))
    }
    df <- read.csv(sample_path, stringsAsFactors = FALSE)
  } else {
    if (is.null(csv_content) || !is.character(csv_content) || trimws(csv_content) == "") {
      return(list(valid = FALSE, message = "Error: Uploaded CSV content is empty."))
    }
    df <- tryCatch(
      read.csv(text = csv_content, stringsAsFactors = FALSE),
      error = function(e) NULL
    )
    if (is.null(df)) {
      return(list(valid = FALSE, message = "Error: Could not parse the uploaded CSV file."))
    }
  }

  if (nrow(df) < 2) {
    return(list(valid = FALSE, message = "Error: Dataset must have at least 2 rows."))
  }

  is_num <- sapply(df, is.numeric)
  if (sum(is_num) < 2) {
    return(list(valid = FALSE, message = "Error: Dataset must contain at least 2 numeric columns."))
  }

  non_num_cols <- names(df)[!is_num]
  X_df <- df[, is_num, drop = FALSE]

  if (any(is.na(X_df))) {
    return(list(
      valid = FALSE,
      message = "Error: Dataset contains missing values (NA) in numeric columns. Please clean the CSV and re-upload."
    ))
  }

  list(
    valid = TRUE,
    X_df = X_df,
    numeric_columns = colnames(X_df),
    excluded_columns = non_num_cols,
    n_rows = nrow(X_df),
    n_cols = ncol(X_df)
  )
}

compute_pca_analysis <- function(source = "sample", csv_content = NULL, k = 2) {
  loaded <- load_and_validate_csv(source = source, csv_content = csv_content)
  if (!loaded$valid) {
    return(list(valid = FALSE, message = loaded$message))
  }

  X <- as.matrix(loaded$X_df)
  k <- suppressWarnings(as.integer(k))
  if (is.na(k)) k <- min(2, ncol(X))
  k <- max(1, min(k, ncol(X)))

  # Step 1: Center data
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

  variance_summary <- lapply(seq_len(ncol(X)), function(i) {
    list(
      component = paste0("PC", i),
      eigenvalue = round(eigenvalues[i], 4),
      explained_variance_pct = round(explained_ratio[i] * 100, 2),
      cumulative_variance_pct = round(cum_ratio[i] * 100, 2)
    )
  })

  # Step 6: Project centered data onto top k principal components
  W <- eigenvectors[, seq_len(k), drop = FALSE]
  transformed_mat <- X_centered %*% W
  pc_names <- paste0("PC", seq_len(k))
  colnames(transformed_mat) <- pc_names

  transformed_rows <- lapply(seq_len(nrow(transformed_mat)), function(i) {
    row_list <- list(observation = i)
    for (j in seq_len(k)) {
      row_list[[pc_names[j]]] <- round(transformed_mat[i, j], 4)
    }
    row_list
  })

  note_msg <- if (length(loaded$excluded_columns) > 0) {
    paste0(" (Excluded non-numeric columns: ", paste(loaded$excluded_columns, collapse = ", "), ")")
  } else {
    ""
  }

  list(
    valid = TRUE,
    n_rows = nrow(X),
    n_cols = ncol(X),
    k = k,
    feature_names = colnames(X),
    pc_names = pc_names,
    covariance_matrix = matrix_to_rows(cov_mat, digits = 4),
    loadings_matrix = matrix_to_rows(eigenvectors, digits = 4),
    variance_summary = variance_summary,
    transformed_data = transformed_rows,
    message = paste0("Success: Covariance-based PCA completed with ", k, " principal component(s).", note_msg)
  )
}
