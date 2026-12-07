import React from 'react';

export default function AboutTab() {
  return (
    <div className="card shadow-sm border-0">
      <div className="card-body p-4">
        <h4 className="fw-semibold text-primary-dark mb-3">
          Project Information
        </h4>
        <p>
          <strong>Title:</strong> Matrix Eigenvalue Analysis and Principal
          Component Analysis (PCA)
        </p>
        <p>
          <strong>Academic Level:</strong> The Master's of Computer Science
          (1st Year) Mini-Project
        </p>
        <p>
          <strong>Description:</strong> The Master's of Computer Science |
          Mini-Project | React + Vite Frontend &amp; R Plumber Mathematical
          Backend (Base R Matrix Algebra: <code>eigen</code>, <code>cov</code>,{' '}
          <code>solve</code>, <code>svd</code>, <code>scale</code>).
        </p>

        <hr />

        <h5 className="fw-semibold mb-3">Modules Overview</h5>
        <ul className="list-group list-group-flush">
          <li className="list-group-item px-0">
            <strong>Module 1 — Eigenvalue &amp; Eigenvector Calculator:</strong>{' '}
            Computes eigenvalues and eigenvectors for any valid square matrix
            and numerically verifies the fundamental equation{' '}
            <code>Av = λv</code>.
          </li>
          <li className="list-group-item px-0">
            <strong>Module 2 — Matrix Diagonalization:</strong> Constructs{' '}
            <code>P</code> and <code>D</code>, computes <code>P⁻¹</code> when{' '}
            <code>P</code> is invertible, verifies <code>A = PDP⁻¹</code>, and
            detects non-diagonalizable (defective) matrices.
          </li>
          <li className="list-group-item px-0">
            <strong>Module 3 — Principal Component Analysis (PCA):</strong>{' '}
            Performs covariance-based PCA on sample or uploaded CSV data, sorts
            principal components by descending eigenvalue, computes explained
            variance, reduces dimensions, and plots an interactive 2D scatter
            plot using Recharts.
          </li>
        </ul>
      </div>
    </div>
  );
}
