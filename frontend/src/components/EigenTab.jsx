import React, { useState, useEffect } from 'react';
import { calculateEigen } from '../api/client';
import MatrixTable from './MatrixTable';

const SAMPLE_MATRIX = '4, 1, 0\n1, 4, 1\n0, 1, 4';

export default function EigenTab() {
  const [matrixText, setMatrixText] = useState(SAMPLE_MATRIX);
  const [result, setResult] = useState(null);
  const [loading, setLoading] = useState(false);
  const [errorMsg, setErrorMsg] = useState('');

  const handleCalculate = async (textToRun = matrixText) => {
    setLoading(true);
    setErrorMsg('');
    try {
      const data = await calculateEigen(textToRun);
      if (!data.valid) {
        setResult(null);
        setErrorMsg(data.message || 'Invalid matrix input.');
      } else {
        setResult(data);
      }
    } catch (err) {
      setResult(null);
      setErrorMsg(err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    handleCalculate(SAMPLE_MATRIX);
  }, []);

  const handleLoadSample = () => {
    setMatrixText(SAMPLE_MATRIX);
    handleCalculate(SAMPLE_MATRIX);
  };

  return (
    <div className="row g-4">
      <div className="col-lg-4">
        <div className="card shadow-sm border-0 h-100">
          <div className="card-body">
            <h5 className="card-title fw-semibold text-primary-dark">
              Input Square Matrix (A)
            </h5>
            <p className="text-muted small">
              Enter one row per line. Separate values with commas, semicolons, or spaces.
            </p>
            <div className="mb-3">
              <label htmlFor="eigenMatrixInput" className="form-label fw-medium">
                Matrix A:
              </label>
              <textarea
                id="eigenMatrixInput"
                className="form-control font-monospace"
                rows={6}
                value={matrixText}
                onChange={(e) => setMatrixText(e.target.value)}
                placeholder="4, 1, 0&#10;1, 4, 1&#10;0, 1, 4"
              />
            </div>
            <div className="d-flex flex-wrap gap-2">
              <button
                type="button"
                className="btn btn-outline-secondary"
                onClick={handleLoadSample}
                disabled={loading}
              >
                Load Sample Matrix
              </button>
              <button
                type="button"
                className="btn btn-primary"
                onClick={() => handleCalculate()}
                disabled={loading}
              >
                {loading ? 'Calculating...' : 'Calculate Eigenvalues'}
              </button>
            </div>
          </div>
        </div>
      </div>

      <div className="col-lg-8">
        {loading && (
          <div className="alert alert-info d-flex align-items-center gap-2">
            <div className="spinner-border spinner-border-sm" role="status" />
            <span>Computing eigenvalues and verifying Av = λv in R...</span>
          </div>
        )}

        {errorMsg && (
          <div className="alert alert-danger" role="alert">
            {errorMsg}
          </div>
        )}

        {result && result.valid && (
          <>
            <div
              className={`alert ${
                result.all_verified ? 'alert-success' : 'alert-warning'
              }`}
              role="alert"
            >
              {result.message}
            </div>

            <div className="card shadow-sm border-0 mb-3">
              <div className="card-body">
                <h5 className="card-title fw-semibold">Original Matrix (A)</h5>
                <MatrixTable matrix={result.original_matrix} />
              </div>
            </div>

            <div className="row g-3 mb-3">
              <div className="col-md-5">
                <div className="card shadow-sm border-0 h-100">
                  <div className="card-body">
                    <h5 className="card-title fw-semibold">Eigenvalues (λ)</h5>
                    <div className="table-responsive">
                      <table className="table table-bordered table-sm align-middle mb-0">
                        <thead className="table-light">
                          <tr>
                            <th>Index</th>
                            <th className="text-center">Eigenvalue</th>
                          </tr>
                        </thead>
                        <tbody>
                          {result.eigenvalues.map((item, idx) => (
                            <tr key={idx}>
                              <td className="fw-semibold">{item.index}</td>
                              <td className="text-center font-monospace">
                                {item.value}
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  </div>
                </div>
              </div>

              <div className="col-md-7">
                <div className="card shadow-sm border-0 h-100">
                  <div className="card-body">
                    <h5 className="card-title fw-semibold">
                      Eigenvectors Matrix (Columns = vᵢ)
                    </h5>
                    <MatrixTable matrix={result.eigenvectors} colPrefix="v" />
                  </div>
                </div>
              </div>
            </div>

            <div className="card shadow-sm border-0">
              <div className="card-body">
                <h5 className="card-title fw-semibold">
                  Verification of Eigenvalue Equation (Av = λv)
                </h5>
                <p className="text-muted small">
                  Checks whether ||Av - λv|| is within numerical tolerance (1e-6) for each eigenpair.
                </p>
                <div className="table-responsive">
                  <table className="table table-bordered table-sm align-middle mb-0">
                    <thead className="table-light">
                      <tr>
                        <th>Eigenpair</th>
                        <th className="text-center">Eigenvalue (λ)</th>
                        <th className="text-center">Max |Av - λv| Error</th>
                        <th className="text-center">Status</th>
                      </tr>
                    </thead>
                    <tbody>
                      {result.verification.map((row, idx) => (
                        <tr key={idx}>
                          <td className="fw-semibold">{row.eigenpair}</td>
                          <td className="text-center font-monospace">
                            {row.eigenvalue}
                          </td>
                          <td className="text-center font-monospace">
                            {row.max_error}
                          </td>
                          <td className="text-center">
                            <span
                              className={`badge ${
                                row.status === 'Verified'
                                  ? 'bg-success'
                                  : 'bg-danger'
                              }`}
                            >
                              {row.status}
                            </span>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            </div>
          </>
        )}
      </div>
    </div>
  );
}
