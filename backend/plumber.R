# ==============================================================================
# Plumber REST API for Matrix Eigenvalue Analysis & PCA
# Runs on http://localhost:8000
# ==============================================================================

library(plumber)
library(jsonlite)

source("math_helpers.R")

#* @apiTitle Matrix Eigenvalue Analysis and PCA API
#* @apiDescription REST API backend using Base R matrix algebra for M.Sc. CS Mini-Project.

#* Enable CORS so the React frontend (http://localhost:5173) can communicate with R
#* @filter cors
function(req, res) {
  res$setHeader("Access-Control-Allow-Origin", "*")
  res$setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
  res$setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization")
  if (req$REQUEST_METHOD == "OPTIONS") {
    res$status <- 200
    return(list())
  }
  plumber::forward()
}

#* Health check endpoint
#* @get /api/health
#* @serializer unboxedJSON
function() {
  list(status = "ok", service = "R Matrix & PCA Plumber API")
}

#* Module 1: Eigenvalue and eigenvector calculation + Av = lambda*v verification
#* @post /api/eigen
#* @serializer unboxedJSON
function(req) {
  body <- tryCatch(jsonlite::fromJSON(req$postBody), error = function(e) list())
  compute_eigen_analysis(body$matrix_text)
}

#* Module 1b: Dedicated verification of Av = lambda*v
#* @post /api/eigen/verify
#* @serializer unboxedJSON
function(req) {
  body <- tryCatch(jsonlite::fromJSON(req$postBody), error = function(e) list())
  res <- compute_eigen_analysis(body$matrix_text)
  if (!res$valid) return(res)
  list(
    valid = TRUE,
    all_verified = res$all_verified,
    verification = res$verification,
    message = res$message
  )
}

#* Module 2: Matrix diagonalization (A = P D P^-1)
#* @post /api/diagonalize
#* @serializer unboxedJSON
function(req) {
  body <- tryCatch(jsonlite::fromJSON(req$postBody), error = function(e) list())
  compute_diagonalization(body$matrix_text)
}

#* Module 2b: Matrix inverse calculation
#* @post /api/matrix/inverse
#* @serializer unboxedJSON
function(req) {
  body <- tryCatch(jsonlite::fromJSON(req$postBody), error = function(e) list())
  compute_matrix_inverse(body$matrix_text)
}

#* Module 3a: Validate CSV dataset (sample or uploaded)
#* @post /api/pca/process-csv
#* @serializer unboxedJSON
function(req) {
  body <- tryCatch(jsonlite::fromJSON(req$postBody), error = function(e) list())
  source_type <- ifelse(is.null(body$source), "sample", body$source)
  loaded <- load_and_validate_csv(source = source_type, csv_content = body$csv_content)
  if (!loaded$valid) return(loaded)
  list(
    valid = TRUE,
    n_rows = loaded$n_rows,
    n_cols = loaded$n_cols,
    numeric_columns = loaded$numeric_columns,
    excluded_columns = loaded$excluded_columns,
    message = "CSV dataset validated successfully."
  )
}

#* Module 3b: Sample covariance matrix
#* @post /api/pca/covariance
#* @serializer unboxedJSON
function(req) {
  body <- tryCatch(jsonlite::fromJSON(req$postBody), error = function(e) list())
  source_type <- ifelse(is.null(body$source), "sample", body$source)
  res <- compute_pca_analysis(source = source_type, csv_content = body$csv_content, k = 2)
  if (!res$valid) return(res)
  list(
    valid = TRUE,
    feature_names = res$feature_names,
    covariance_matrix = res$covariance_matrix
  )
}

#* Module 3c: Explained variance summary
#* @post /api/pca/variance
#* @serializer unboxedJSON
function(req) {
  body <- tryCatch(jsonlite::fromJSON(req$postBody), error = function(e) list())
  source_type <- ifelse(is.null(body$source), "sample", body$source)
  res <- compute_pca_analysis(source = source_type, csv_content = body$csv_content, k = 2)
  if (!res$valid) return(res)
  list(
    valid = TRUE,
    variance_summary = res$variance_summary
  )
}

#* Module 3d: Dimensionality reduction / Full PCA
#* @post /api/pca
#* @serializer unboxedJSON
function(req) {
  body <- tryCatch(jsonlite::fromJSON(req$postBody), error = function(e) list())
  source_type <- ifelse(is.null(body$source), "sample", body$source)
  k_val <- ifelse(is.null(body$k), 2, body$k)
  compute_pca_analysis(source = source_type, csv_content = body$csv_content, k = k_val)
}

#* Module 3e: Alias endpoint for dimensionality reduction
#* @post /api/pca/reduce
#* @serializer unboxedJSON
function(req) {
  body <- tryCatch(jsonlite::fromJSON(req$postBody), error = function(e) list())
  source_type <- ifelse(is.null(body$source), "sample", body$source)
  k_val <- ifelse(is.null(body$k), 2, body$k)
  compute_pca_analysis(source = source_type, csv_content = body$csv_content, k = k_val)
}
