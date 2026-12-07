import React from 'react';

function formatCellValue(val) {
  if (val === null || val === undefined) {
    return '—';
  }
  if (typeof val === 'object') {
    return JSON.stringify(val);
  }
  return val;
}

function normalizeMatrixData(matrix, { rowLabels, colLabels, rowPrefix, colPrefix, rowKey }) {
  if (matrix === null || matrix === undefined) {
    return null;
  }

  // Handle a single plain object by wrapping it as a 1-row array
  const source =
    !Array.isArray(matrix) && typeof matrix === 'object' ? [matrix] : matrix;

  if (!Array.isArray(source) || source.length === 0) {
    return null;
  }

  const firstItem = source[0];

  // Case 1: Array of objects (e.g., named rows returned by R Plumber / jsonlite)
  if (firstItem !== null && typeof firstItem === 'object' && !Array.isArray(firstItem)) {
    const allKeys = Array.from(
      source.reduce((keySet, row) => {
        if (row && typeof row === 'object' && !Array.isArray(row)) {
          Object.keys(row).forEach((k) => {
            if (!rowKey || k !== rowKey) {
              keySet.add(k);
            }
          });
        }
        return keySet;
      }, new Set())
    );

    const headers =
      Array.isArray(colLabels) && colLabels.length === allKeys.length
        ? colLabels
        : allKeys;

    const rows = source.map((row) =>
      allKeys.map((key) =>
        row && typeof row === 'object' ? formatCellValue(row[key]) : '—'
      )
    );

    const computedRowLabels = source.map((row, idx) => {
      if (rowLabels && rowLabels[idx] !== undefined && rowLabels[idx] !== null) {
        return formatCellValue(rowLabels[idx]);
      }
      if (rowKey && row && typeof row === 'object' && row[rowKey] !== undefined) {
        return `${rowPrefix} ${formatCellValue(row[rowKey])}`;
      }
      return `${rowPrefix} ${idx + 1}`;
    });

    return { headers, rows, computedRowLabels };
  }

  // Case 2: Standard 2D array (or 1D array of primitives)
  const numCols = Array.isArray(firstItem)
    ? firstItem.length
    : 1;

  const headers = Array.from({ length: numCols }).map((_, j) =>
    colLabels && colLabels[j] !== undefined && colLabels[j] !== null
      ? formatCellValue(colLabels[j])
      : `${colPrefix} ${j + 1}`
  );

  const rows = source.map((row) => {
    const cells = Array.isArray(row) ? row : [row];
    return cells.map((val) => formatCellValue(val));
  });

  const computedRowLabels = source.map((_, idx) =>
    rowLabels && rowLabels[idx] !== undefined && rowLabels[idx] !== null
      ? formatCellValue(rowLabels[idx])
      : `${rowPrefix} ${idx + 1}`
  );

  return { headers, rows, computedRowLabels };
}

export default function MatrixTable({
  matrix,
  rowLabels = null,
  colLabels = null,
  rowPrefix = 'Row',
  colPrefix = 'Col',
  rowKey = null,
  cornerLabel = '#',
}) {
  const normalized = normalizeMatrixData(matrix, {
    rowLabels,
    colLabels,
    rowPrefix,
    colPrefix,
    rowKey,
  });

  if (!normalized || normalized.rows.length === 0) {
    return <p className="text-muted mb-0">No matrix data available.</p>;
  }

  const { headers, rows, computedRowLabels } = normalized;

  return (
    <div className="table-responsive">
      <table className="table table-bordered table-sm table-hover align-middle math-table mb-0">
        <thead className="table-light">
          <tr>
            <th scope="col" className="text-muted fw-semibold">
              {cornerLabel}
            </th>
            {headers.map((header, j) => (
              <th key={j} scope="col" className="text-center fw-semibold">
                {header}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((row, i) => (
            <tr key={i}>
              <th scope="row" className="table-light text-muted fw-semibold">
                {computedRowLabels[i]}
              </th>
              {row.map((val, j) => (
                <td key={j} className="text-center font-monospace">
                  {val}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
