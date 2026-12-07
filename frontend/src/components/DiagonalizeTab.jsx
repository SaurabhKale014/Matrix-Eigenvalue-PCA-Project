import React, { useState, useEffect } from 'react';
import { diagonalizeMatrix } from '../api/client';
import MatrixTable from './MatrixTable';

const SAMPLE_DIAG = '4, 1\n2, 3';
const SAMPLE_NON_DIAG = '2, 1\n0, 2';

export default function DiagonalizeTab() {
  const [matrixText, setMatrixText] = useState(SAMPLE_DIAG);
  const [result, setResult] = useState(null);
  const [loading, setLoading] = useState(false);
  const [errorMsg, setErrorMsg] = useState('');

  const handleDiagonalize = async (textToRun = matrixText) => {
    setLoading(true);
    setErrorMsg('');
    try {
      const data = await diagonalizeMatrix(textToRun);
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
    handleDiagonalize(SAMPLE_DIAG);
  }, []);

  const loadSample = (sample) => {
    setMatrixText(sample);
    handleDiagonalize(sample);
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
              Diagonalization decomposes A into P D P⁻¹ where D is diagonal and P contains eigenvectors.
            </p>
            <div className="mb-3">
              <label htmlFor="diagMatrixInput" className="form-label fw-medium">
                Matrix A:
              </label>
              <textarea
                id="diagMatrixInput"
                className="form-control font-monospace"
                rows={6}
                value={matrixText}
                onChange={(e) => setMatrixText(e.target.value)}
                placeholder="4, 1&#10;2, 3"
              />
            </div>
            <div className="d-grid gap-2">
              <button
                type="button"
                className="btn btn-outline-secondary"
                onClick={() => loadSample(SAMPLE_DIAG)}
                disabled={loading}
              >
                Sample (Diagonalizable)
              </button>
              <button
                type="button"
                className="btn btn-outline-warning text-dark"
                onClick={() => loadSample(SAMPLE_NON_DIAG)}
                disabled={loading}
              >
                Sample (Non-Diagonalizable)
              </button>
              <button
                type="button"
                className="btn btn-primary"
                onClick={() => handleDiagonalize()}
                disabled={loading}
              >
                {loading ? 'Diagonalizing...' : 'Diagonalize Matrix'}
              </button>
            </div>
          </div>
        </div>
      </div>

      <div className="col-lg-8">
        {loading && (
          <div className="alert alert-info d-flex align-items-center gap-2">
            <div className="spinner-border spinner-border-sm" role="status" />
            <span>Computing P, D, P⁻¹ and verifying A = PDP⁻¹ in R...</span>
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
                !result.diagonalizable
                  ? 'alert-warning'
                  : result.verified
                  ? 'alert-success'
                  : 'alert-warning'
              }`}
              role="alert"
            >
              {result.message}
            </div>

            <div className="row g-3 mb-3">
              <div className="col-md-6">
                <div className="card shadow-sm border-0 h-100">
                  <div className="card-body">
                    <h5 className="card-title fw-semibold">Original Matrix (A)</h5>
                    <MatrixTable matrix={result.original_matrix} />
                  </div>
                </div>
              </div>

              <div className="col-md-6">
                <div className="card shadow-sm border-0 h-100">
                  <div className="card-body">
                    <h5 className="card-title fw-semibold">
                      Reconstructed Matrix (P D P⁻¹)
                    </h5>
                    {result.diagonalizable ? (
                      <>
                        <MatrixTable matrix={result.reconstructed_matrix} />
                        <div className="mt-2 small text-muted">
                          Max Reconstruction Error:{' '}
                          <span className="font-monospace fw-semibold">
                            {result.max_error}
                          </span>{' '}
                          | Status:{' '}
                          <span
                            className={`badge ${
                              result.verified ? 'bg-success' : 'bg-warning text-dark'
                            }`}
                          >
                            {result.verified ? 'Verified' : 'Exceeded Tolerance'}
                          </span>
                        </div>
                      </>
                    ) : (
                      <p className="text-muted mb-0">
                        Cannot Reconstruct (Non-Diagonalizable)
                      </p>
                    )}
                  </div>
                </div>
              </div>
            </div>

            <div className="row g-3">
              <div className="col-md-4">
                <div className="card shadow-sm border-0 h-100">
                  <div className="card-body">
                    <h5 className="card-title fw-semibold">
                      Eigenvector Matrix (P)
                    </h5>
                    <MatrixTable matrix={result.P} colPrefix="v" />
                  </div>
                </div>
              </div>

              <div className="col-md-4">
                <div className="card shadow-sm border-0 h-100">
                  <div className="card-body">
                    <h5 className="card-title fw-semibold">
                      Diagonal Matrix (D)
                    </h5>
                    <MatrixTable matrix={result.D} />
                  </div>
                </div>
              </div>

              <div className="col-md-4">
                <div className="card shadow-sm border-0 h-100">
                  <div className="card-body">
                    <h5 className="card-title fw-semibold">
                      Inverse Matrix (P⁻¹)
                    </h5>
                    {result.diagonalizable ? (
                      <MatrixTable matrix={result.P_inv} />
                    ) : (
                      <p className="text-muted mb-0">Not Invertible</p>
                    )}
                  </div>
                </div>
              </div>
            </div>
          </>
        )}
      </div>
    </div>
  );
}
