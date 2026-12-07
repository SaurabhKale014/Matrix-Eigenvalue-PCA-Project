# Project Report: Matrix Eigenvalue Analysis and Principal Component Analysis (PCA) Using R

**Technology Stack:** R, Shiny, Base R Matrix Algebra, ggplot2  

---

## 1. Introduction

Linear algebra is a foundational pillar of computer science, scientific computing, and machine learning. Among its most important concepts are **eigenvalues** and **eigenvectors**, which reveal the intrinsic scaling directions of a linear transformation. These concepts directly enable **matrix diagonalization**—simplifying matrix powers and linear systems—and **Principal Component Analysis (PCA)**, one of the most widely used unsupervised dimensionality reduction techniques in data science.

This mini-project bridges theoretical linear algebra and practical data analysis by implementing an interactive **R Shiny** web application. Users can compute and verify eigenvalues and eigenvectors, test matrix diagonalization, and perform covariance-based PCA on sample or custom CSV datasets.

---

## 2. Problem Statement

Students learning linear algebra and multivariate statistics often struggle to connect abstract matrix equations ($Av = \lambda v$, $A = PDP^{-1}$) with real-world applications like PCA. Existing black-box tools hide intermediate matrices such as the sample covariance matrix, eigenvector loadings, and reconstruction errors. There is a need for a simple, transparent, interactive tool that:
1. Validates user-supplied matrices and datasets.
2. Computes all intermediate and final mathematical results dynamically using base R.
3. Numerically verifies theoretical identities and clearly reports edge cases (such as non-diagonalizable matrices or missing values).

---

## 3. Objectives

- To build an interactive web-based dashboard using **R Shiny**.
- To implement an **Eigenvalue and Eigenvector Calculator** with automated verification of $Av = \lambda v$.
- To implement **Matrix Diagonalization** ($A = PDP^{-1}$) with invertibility checks and numerical reconstruction verification.
- To implement **Covariance-based PCA** for dimensionality reduction and 2D visualization using **ggplot2**.
- To provide clear, beginner-friendly, well-documented R code suitable for academic demonstration.

---

## 4. Theory

### 4.1 Eigenvalues and Eigenvectors
For a square matrix $A \in \mathbb{R}^{n \times n}$, a non-zero vector $v \in \mathbb{C}^n$ is an **eigenvector** of $A$ with corresponding **eigenvalue** $\lambda \in \mathbb{C}$ if:

$$Av = \lambda v$$

This is equivalent to solving the characteristic equation:

$$\det(A - \lambda I) = 0$$

### 4.2 Matrix Diagonalization
A square matrix $A \in \mathbb{R}^{n \times n}$ is **diagonalizable** if it has $n$ linearly independent eigenvectors. Let $P$ be the matrix whose columns are these eigenvectors, and $D = \text{diag}(\lambda_1, \lambda_2, \dots, \lambda_n)$ be the diagonal matrix of corresponding eigenvalues. Since the eigenvectors are linearly independent, $P$ is invertible and:

$$A = PDP^{-1}$$

If $P$ is singular (fewer than $n$ linearly independent eigenvectors), the matrix $A$ is **defective** and cannot be diagonalized.

### 4.3 Principal Component Analysis (PCA)
Given a dataset $X \in \mathbb{R}^{m \times n}$ with $m$ observations and $n$ numeric features:
1. **Mean Centering:** Subtract the column means from each feature to obtain $X_{\text{centered}}$.
2. **Sample Covariance Matrix:** Compute $\Sigma = \frac{1}{m - 1} X_{\text{centered}}^T X_{\text{centered}}$.
3. **Eigendecomposition:** Solve $\Sigma v_i = \lambda_i v_i$. Because $\Sigma$ is symmetric and positive semi-definite, all eigenvalues $\lambda_i \ge 0$ are real and eigenvectors are orthogonal.
4. **Component Selection:** Sort eigenvalues in descending order $\lambda_1 \ge \lambda_2 \ge \dots \ge \lambda_n$. The proportion of variance explained by the $i$-th principal component is:
   $$\text{Explained Variance}_i = \frac{\lambda_i}{\sum_{j=1}^{n} \lambda_j}$$
5. **Dimension Reduction:** Select the top $k$ eigenvectors to form projection matrix $W \in \mathbb{R}^{n \times k}$, and compute the reduced dataset:
   $$Z = X_{\text{centered}} W \in \mathbb{R}^{m \times k}$$

---

## 5. Methodology

The project follows a modular design implemented in a single Shiny application (`app.R`) backed by a sample dataset (`sample_data.csv`):
1. **Input & Validation Layer:** Custom helper functions parse text-based matrices, enforce square dimensions and finite numeric values, and validate uploaded CSV files for numeric columns and missing (`NA`) values.
2. **Computation Layer:** Base R matrix functions (`eigen()`, `diag()`, `solve()`, `svd()`, `cov()`, `scale()`, and `%*%`) perform all linear algebra operations dynamically without hard-coded outputs.
3. **Verification Layer:** Numerical tolerances (`1e-6` for verification, `1e-8` for singularity checks) confirm theoretical identities.
4. **Presentation Layer:** Shiny `tabsetPanel` separates the three mathematical modules and an About section, displaying structured tables, status banners, and a `ggplot2` scatter plot.

---

## 6. Algorithms

### Algorithm 1: Eigenvalue & Eigenvector Verification
1. Read multi-line matrix input and parse into numeric matrix $A$.
2. Validate that $\text{nrow}(A) = \text{ncol}(A)$ and all entries are finite numbers.
3. Compute `eig <- eigen(A)` to obtain eigenvalues $\lambda$ and eigenvectors $V$.
4. For each eigenpair $i = 1, \dots, n$:
   - Compute $Av_i$ and $\lambda_i v_i$.
   - Calculate error $e_i = \max |Av_i - \lambda_i v_i|$.
   - Mark pair as **Verified** if $e_i < 10^{-6}$.
5. Display $A$, $\lambda$, $V$, and verification table.

### Algorithm 2: Matrix Diagonalization
1. Parse and validate square matrix $A$.
2. Compute `eig <- eigen(A)`, set $P = \text{eig\$vectors}$ and $D = \text{diag}(\text{eig\$values})$.
3. Compute smallest singular value of $P$ via `min(svd(P)$d)`.
4. If smallest singular value $< 10^{-8}$, report that $A$ is **not diagonalizable** and stop.
5. Otherwise, compute $P^{-1} = \text{solve}(P)$ and reconstruct $\hat{A} = P D P^{-1}$.
6. Compute reconstruction error $\max |A - \hat{A}|$ and verify it is $< 10^{-6}$.

### Algorithm 3: Covariance-Based PCA
1. Load `sample_data.csv` or user-uploaded CSV.
2. Validate at least 2 rows, at least 2 numeric columns, and zero `NA` values in numeric columns.
3. Center numeric matrix $X$: `X_centered <- scale(X, center = TRUE, scale = FALSE)`.
4. Compute covariance matrix `cov_mat <- cov(X)`.
5. Compute `eig <- eigen(cov_mat)` and sort eigenvalues/eigenvectors in descending order.
6. Compute explained variance ratio $\lambda_i / \sum \lambda_j$ and cumulative variance.
7. Accept user-selected $k$ ($1 \le k \le n$) and project $Z = X_{\text{centered}} W_k$.
8. If $k = 2$, render a `ggplot2` scatter plot of `PC1` vs `PC2`.

---

## 7. System Requirements

### Software Requirements
- **Operating System:** Windows / macOS / Linux
- **Language:** R ($\ge$ 4.0.0)
- **IDE:** RStudio (recommended)
- **Packages:** `shiny`, `ggplot2`

### Hardware Requirements
- **Processor:** Dual-core CPU or higher
- **RAM:** 2 GB minimum (4 GB recommended)
- **Storage:** 50 MB free disk space

---

## 8. Implementation

The application is implemented in [app.R](../app.R) with supporting sample data in [sample_data.csv](../sample_data.csv):

- **Helper Functions:**
  - `parse_square_matrix()`: Splits text by lines and delimiters (`[,;\s]+`), checks uniform row lengths, verifies square shape, and converts entries to numeric.
  - `format_values()` and `matrix_to_df()`: Format real and complex numbers cleanly for `renderTable()`.
- **UI (`fluidPage`):**
  - Styled header banner and `tabsetPanel` with four tabs: *Eigenvalue Calculator*, *Matrix Diagonalization*, *PCA & Dimension Reduction*, and *About Project*.
- **Server (`server`):**
  - Reactive expressions (`eventReactive`, `reactive`) isolate each module's state and display clear success, warning, or error banners.

---

## 9. Results

> **[NOTE FOR STUDENT — ADD AFTER EXECUTION]**  
> The application has not yet been executed in RStudio in this environment. After running `shiny::runApp()` in RStudio, insert actual screenshots and observed outputs below:

1. **Module 1 (Eigenvalue Calculator):**
   - *[Placeholder: Insert screenshot of Eigenvalue Calculator tab with sample 3x3 matrix and verification table]*
   - *[Placeholder: Record observed eigenvalues and max verification error]*

2. **Module 2 (Matrix Diagonalization):**
   - *[Placeholder: Insert screenshot of Diagonalizable 2x2 matrix showing P, D, P⁻¹, and reconstructed matrix]*
   - *[Placeholder: Insert screenshot of Non-Diagonalizable matrix warning message]*

3. **Module 3 (PCA & Dimension Reduction):**
   - *[Placeholder: Insert screenshot of PCA tab using `sample_data.csv` showing covariance matrix, explained variance table, and `PC1` vs `PC2` scatter plot]*

---

## 10. Conclusion

This project successfully demonstrates the mathematical connection between matrix eigenvalues, diagonalization, and Principal Component Analysis using R and Shiny. By implementing covariance-based PCA and matrix verification from base R primitives, the application provides both an educational visualization tool and a practical dimensionality reduction utility suitable for academic demonstration.

---

## 11. Future Scope

- Add **Correlation-based PCA** (standardizing features with `scale. = TRUE`) alongside covariance-based PCA for datasets with different feature units.
- Add a **Scree Plot** and **Biplot** to visualize variance drop-off and feature loadings together.
- Support **3D PCA Scatter Plots** (using `plotly`) when 3 principal components are selected.
- Allow **CSV export** of the transformed reduced-dimensional dataset.

---

## 12. References

1. Strang, G. (2016). *Introduction to Linear Algebra* (5th ed.). Wellesley-Cambridge Press.
2. Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a review and recent developments. *Philosophical Transactions of the Royal Society A*, 374(2065).
3. R Core Team. *R: A Language and Environment for Statistical Computing*. R Foundation for Statistical Computing, Vienna, Austria. https://www.R-project.org/
4. Chang, W., Cheng, J., Allaire, J., Sievert, C., Schloerke, B., Xie, Y., Allen, J., McPherson, J., Dipert, A., & Borges, B. *shiny: Web Application Framework for R*. https://shiny.posit.co/
5. Wickham, H. (2016). *ggplot2: Elegant Graphics for Data Analysis*. Springer-Verlag New York.
