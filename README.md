# Matrix Eigenvalue Analysis and Principal Component Analysis (PCA) Using R

An academic mini-project for **M.Sc. Computer Science (1st Year)** featuring a modern **React + Vite** frontend connected to an **R Plumber** REST API backend (using Base R matrix algebra), with the original **R Shiny** application preserved as a backup.

---

## Project Architecture

- **Frontend (`frontend/`):** React, Vite, JavaScript, Bootstrap 5, Recharts
  - Runs at: `http://localhost:5173`
- **Backend (`backend/`):** R, Plumber REST API, `jsonlite`, Base R (`eigen`, `cov`, `solve`, `svd`, `scale`)
  - Runs at: `http://localhost:8000`
- **Original Shiny Backup:** `app.R` (preserved unchanged)

---

## Project Structure

```text
Matrix_Eigenvalue_PCA_Project/
├── backend/
│   ├── math_helpers.R       # Base R matrix & PCA calculation functions
│   ├── plumber.R            # Plumber REST API endpoints & CORS filter
│   └── run_api.R            # Script to start the R backend on port 8000
├── frontend/
│   ├── src/
│   │   ├── api/client.js    # HTTP client using VITE_API_BASE_URL
│   │   ├── components/
│   │   │   ├── EigenTab.jsx
│   │   │   ├── DiagonalizeTab.jsx
│   │   │   ├── PcaTab.jsx
│   │   │   ├── AboutTab.jsx
│   │   │   └── MatrixTable.jsx
│   │   ├── App.jsx
│   │   ├── App.css
│   │   └── main.jsx
│   ├── .env                 # VITE_API_BASE_URL=http://localhost:8000
│   ├── .env.example
│   ├── index.html
│   ├── package.json
│   └── vite.config.js
├── report/
│   └── Project_Report.md    # Academic mini-project report draft
├── app.R                    # Original Shiny application (preserved backup)
├── sample_data.csv          # Sample 20x4 dataset for PCA
└── README.md                # Setup and execution instructions
```

---

## 1. How to Install Node.js

1. Download the **LTS** version of Node.js (v18+ or v22+) from [https://nodejs.org/](https://nodejs.org/).
2. Run the installer with default options (ensure **npm** is included).
3. Verify installation in a terminal:
   ```bash
   node --version
   npm --version
   ```

---

## 2. How to Install R Packages

Open **R** or **RStudio** and run the following command in the R console:

```r
install.packages(c("plumber", "jsonlite"))
```

*(Optional, if you also want to run the original Shiny backup `app.R`:)*
```r
install.packages(c("shiny", "ggplot2"))
```

---

## 3. How to Start the R Backend in RStudio

1. Open **RStudio**.
2. Set the working directory to the `backend/` folder:
   ```r
   setwd("f:/MMIT/Matrix_Eigenvalue_PCA_Project/backend")
   ```
   *(Replace the path if your project is located elsewhere.)*
3. Start the Plumber API server:
   ```r
   source("run_api.R")
   ```
4. Confirm in the RStudio console that the server is listening at:
   ```text
   Running plumber API at http://0.0.0.0:8000
   ```
   Keep RStudio running while using the React frontend.

---

## 4. How to Start the React Frontend in VS Code

1. Open the `Matrix_Eigenvalue_PCA_Project/frontend` folder in **VS Code**.
2. Open the VS Code integrated terminal (`Ctrl + \``).
3. Install frontend dependencies (first time only):
   ```bash
   npm install
   ```
4. Verify `.env` contains:
   ```env
   VITE_API_BASE_URL=http://localhost:8000
   ```
5. Start the Vite development server:
   ```bash
   npm run dev
   ```

---

## 5. How to Access the Application in a Browser

1. Ensure **both** the R backend (`http://localhost:8000`) and React frontend (`http://localhost:5173`) are running.
2. Open your web browser and navigate to:
   **[http://localhost:5173](http://localhost:5173)**
3. Check the top-right status badge in the header: it will show **R Backend Connected** when communication with `http://localhost:8000` succeeds.

---

## REST API Endpoints (`backend/plumber.R`)

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/api/health` | Backend health check |
| `POST` | `/api/eigen` | Eigenvalues, eigenvectors, and $Av = \lambda v$ verification |
| `POST` | `/api/eigen/verify` | Dedicated $Av = \lambda v$ verification |
| `POST` | `/api/diagonalize` | Matrix diagonalization ($P, D, P^{-1}, PDP^{-1}$) |
| `POST` | `/api/matrix/inverse` | Matrix inverse with singularity detection |
| `POST` | `/api/pca/process-csv` | Validate CSV numeric columns and missing values |
| `POST` | `/api/pca/covariance` | Sample covariance matrix |
| `POST` | `/api/pca/variance` | Eigenvalues and explained variance summary |
| `POST` | `/api/pca` & `/api/pca/reduce` | Full covariance-based PCA and dimensionality reduction |

---

## Running the Original Shiny Backup (Optional)

To run the original Shiny version:
```r
setwd("f:/MMIT/Matrix_Eigenvalue_PCA_Project")
shiny::runApp()
```
