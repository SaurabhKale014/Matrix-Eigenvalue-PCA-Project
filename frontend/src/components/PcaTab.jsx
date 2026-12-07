import React, { useState, useEffect } from 'react';
import {
  ScatterChart,
  Scatter,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  ReferenceLine,
} from 'recharts';
import { runPcaAnalysis } from '../api/client';
import MatrixTable from './MatrixTable';

export default function PcaTab() {
  const [source, setSource] = useState('sample');
  const [csvContent, setCsvContent] = useState('');
  const [fileName, setFileName] = useState('');
  const [k, setK] = useState(2);
  const [result, setResult] = useState(null);
  const [loading, setLoading] = useState(false);
  const [errorMsg, setErrorMsg] = useState('');

  const executePca = async (src = source, csv = csvContent, numComponents = k) => {
    if (src === 'upload' && !csv) {
      setResult(null);
      setErrorMsg('Please select a CSV file to upload.');
      return;
    }

    setLoading(true);
    setErrorMsg('');
    try {
      const data = await runPcaAnalysis({
        source: src,
        csvContent: csv,
        k: numComponents,
      });

      if (!data || typeof data !== 'object') {
        setResult(null);
        setErrorMsg('Invalid response received from the R backend.');
      } else if (!data.valid) {
        setResult(null);
        setErrorMsg(data.message || 'PCA calculation failed.');
      } else {
        setResult(data);
        if (typeof data.k === 'number') {
          setK(data.k);
        }
      }
    } catch (err) {
      setResult(null);
      setErrorMsg(err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    executePca('sample', '', 2);
  }, []);

  const handleSourceChange = (newSource) => {
    setSource(newSource);
    if (newSource === 'sample') {
      executePca('sample', '', k);
    } else if (csvContent) {
      executePca('upload', csvContent, k);
    } else {
      setResult(null);
      setErrorMsg('');
    }
  };

  const handleFileChange = (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setFileName(file.name);
    const reader = new FileReader();
    reader.onload = (evt) => {
      const text = evt.target?.result || '';
      setCsvContent(text);
      executePca('upload', text, k);
    };
    reader.readAsText(file);
  };

  const handleKChange = (newK) => {
    const parsedK = Number(newK);
    setK(parsedK);
    executePca(source, csvContent, parsedK);
  };

  const maxComponents = result?.n_cols || 4;
  const pc1Pct = result?.variance_summary?.[0]?.explained_variance_pct ?? 0;
  const pc2Pct = result?.variance_summary?.[1]?.explained_variance_pct ?? 0;

  return (
    <div className="row g-4">
      <div className="col-lg-4">
        <div className="card shadow-sm border-0 h-100">
          <div className="card-body">
            <h5 className="card-title fw-semibold text-primary-dark">
              Dataset Selection
            </h5>
            <div className="mb-3">
              <div className="form-check mb-2">
                <input
                  className="form-check-input"
                  type="radio"
                  name="pcaSource"
                  id="pcaSourceSample"
                  checked={source === 'sample'}
                  onChange={() => handleSourceChange('sample')}
                />
                <label className="form-check-label" htmlFor="pcaSourceSample">
                  Sample Dataset (<code>sample_data.csv</code>)
                </label>
              </div>
              <div className="form-check">
                <input
                  className="form-check-input"
                  type="radio"
                  name="pcaSource"
                  id="pcaSourceUpload"
                  checked={source === 'upload'}
                  onChange={() => handleSourceChange('upload')}
                />
                <label className="form-check-label" htmlFor="pcaSourceUpload">
                  Upload CSV File
                </label>
              </div>
            </div>

            {source === 'upload' && (
              <div className="mb-3">
                <label htmlFor="csvUploadInput" className="form-label fw-medium">
                  Upload CSV File (Numeric Columns)
                </label>
                <input
                  id="csvUploadInput"
                  type="file"
                  accept=".csv,text/csv"
                  className="form-control"
                  onChange={handleFileChange}
                />
                {fileName && (
                  <div className="form-text">Selected: {fileName}</div>
                )}
              </div>
            )}

            <hr />

            <h5 className="card-title fw-semibold text-primary-dark">
              Dimension Reduction Settings
            </h5>
            <div className="mb-3">
              <label htmlFor="pcaKSlider" className="form-label fw-medium">
                Number of Principal Components (k): <strong>{k}</strong>
              </label>
              <input
                id="pcaKSlider"
                type="range"
                className="form-range"
                min={1}
                max={maxComponents}
                step={1}
                value={k}
                onChange={(e) => handleKChange(e.target.value)}
              />
              <div className="d-flex justify-content-between small text-muted">
                <span>1</span>
                <span>{maxComponents}</span>
              </div>
            </div>

            <button
              type="button"
              className="btn btn-primary w-100"
              onClick={() => executePca()}
              disabled={loading}
            >
              {loading ? 'Running PCA...' : 'Run PCA'}
            </button>
          </div>
        </div>
      </div>

      <div className="col-lg-8">
        {loading && (
          <div className="alert alert-info d-flex align-items-center gap-2">
            <div className="spinner-border spinner-border-sm" role="status" />
            <span>Running covariance-based PCA in R...</span>
          </div>
        )}

        {errorMsg && (
          <div className="alert alert-danger" role="alert">
            {errorMsg}
          </div>
        )}

        {result && result.valid && (
          <>
            <div className="alert alert-success" role="alert">
              {result.message}
            </div>

            <div className="row g-3 mb-3">
              <div className="col-md-5">
                <div className="card shadow-sm border-0 h-100">
                  <div className="card-body">
                    <h5 className="card-title fw-semibold">
                      Dataset Dimensions
                    </h5>
                    <table className="table table-bordered table-sm mb-0">
                      <tbody>
                        <tr>
                          <td className="fw-medium">
                            Original Dimensions (Rows × Features)
                          </td>
                          <td className="text-center font-monospace fw-semibold">
                            {result.n_rows} × {result.n_cols}
                          </td>
                        </tr>
                        <tr>
                          <td className="fw-medium">
                            Reduced Dimensions (Rows × PCs)
                          </td>
                          <td className="text-center font-monospace fw-semibold">
                            {result.n_rows} × {result.k}
                          </td>
                        </tr>
                      </tbody>
                    </table>
                  </div>
                </div>
              </div>

              <div className="col-md-7">
                <div className="card shadow-sm border-0 h-100">
                  <div className="card-body">
                    <h5 className="card-title fw-semibold">
                      Explained Variance Summary
                    </h5>
                    <div className="table-responsive">
                      <table className="table table-bordered table-sm align-middle mb-0">
                        <thead className="table-light">
                          <tr>
                            <th>Component</th>
                            <th className="text-center">Eigenvalue</th>
                            <th className="text-center">Explained (%)</th>
                            <th className="text-center">Cumulative (%)</th>
                          </tr>
                        </thead>
                        <tbody>
                          {Array.isArray(result.variance_summary) &&
                            result.variance_summary.map((item, idx) => (
                              <tr key={idx}>
                                <td className="fw-semibold">
                                  {String(item?.component ?? `PC${idx + 1}`)}
                                </td>
                                <td className="text-center font-monospace">
                                  {item?.eigenvalue ?? '—'}
                                </td>
                                <td className="text-center font-monospace">
                                  {item?.explained_variance_pct ?? '—'}%
                                </td>
                                <td className="text-center font-monospace">
                                  {item?.cumulative_variance_pct ?? '—'}%
                                </td>
                              </tr>
                            ))}
                        </tbody>
                      </table>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <div className="card shadow-sm border-0 mb-3">
              <div className="card-body">
                <h5 className="card-title fw-semibold">
                  Sample Covariance Matrix
                </h5>
                <MatrixTable
                  matrix={result.covariance_matrix}
                  rowLabels={result.feature_names}
                  colLabels={result.feature_names}
                />
              </div>
            </div>

            <div className="card shadow-sm border-0 mb-3">
              <div className="card-body">
                <h5 className="card-title fw-semibold">
                  Eigenvectors (Principal Component Loadings)
                </h5>
                <MatrixTable
                  matrix={result.loadings_matrix}
                  rowLabels={result.feature_names}
                  colPrefix="PC"
                />
              </div>
            </div>

            <div className="card shadow-sm border-0 mb-3">
              <div className="card-body">
                <h5 className="card-title fw-semibold">
                  PCA Scatter Plot (When 2 Components Are Selected)
                </h5>
                {result.k !== 2 ? (
                  <div className="alert alert-warning mb-0">
                    Select exactly <strong>2</strong> principal components to display the 2D PCA scatter plot.
                  </div>
                ) : (
                  <div style={{ width: '100%', height: 380 }}>
                    <ResponsiveContainer width="100%" height="100%">
                      <ScatterChart margin={{ top: 20, right: 30, bottom: 25, left: 20 }}>
                        <CartesianGrid strokeDasharray="3 3" />
                        <XAxis
                          type="number"
                          dataKey="PC1"
                          name="PC1"
                          label={{
                            value: `PC1 (${pc1Pct}% Variance Explained)`,
                            position: 'bottom',
                            offset: 5,
                          }}
                        />
                        <YAxis
                          type="number"
                          dataKey="PC2"
                          name="PC2"
                          label={{
                            value: `PC2 (${pc2Pct}% Variance Explained)`,
                            angle: -90,
                            position: 'insideLeft',
                          }}
                        />
                        <ReferenceLine x={0} stroke="#888" strokeDasharray="4 4" />
                        <ReferenceLine y={0} stroke="#888" strokeDasharray="4 4" />
                        <Tooltip cursor={{ strokeDasharray: '3 3' }} />
                        <Scatter
                          name="Observations"
                          data={result.transformed_data}
                          fill="#2c5282"
                        />
                      </ScatterChart>
                    </ResponsiveContainer>
                  </div>
                )}
              </div>
            </div>

            <div className="card shadow-sm border-0">
              <div className="card-body">
                <h5 className="card-title fw-semibold">
                  Transformed (Reduced-Dimensional) Data
                </h5>
                <div style={{ maxHeight: '340px', overflowY: 'auto' }}>
                  <MatrixTable
                    matrix={result.transformed_data}
                    rowKey="observation"
                    rowPrefix="Obs"
                    cornerLabel="Obs #"
                    colLabels={Array.isArray(result.pc_names) ? result.pc_names : null}
                  />
                </div>
              </div>
            </div>
          </>
        )}
      </div>
    </div>
  );
}
