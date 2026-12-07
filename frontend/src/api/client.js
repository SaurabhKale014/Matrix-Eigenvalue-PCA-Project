const API_BASE_URL =
  import.meta.env.VITE_API_BASE_URL || 'http://localhost:8000';

async function postJson(endpoint, payload = {}) {
  let response;
  try {
    response = await fetch(`${API_BASE_URL}${endpoint}`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(payload),
    });
  } catch (err) {
    throw new Error(
      `Cannot connect to R Plumber backend at ${API_BASE_URL}. Ensure the R backend is running on port 8000.`
    );
  }

  if (!response.ok) {
    throw new Error(`Backend HTTP error: ${response.status} ${response.statusText}`);
  }

  return response.json();
}

export async function checkBackendHealth() {
  try {
    const res = await fetch(`${API_BASE_URL}/api/health`);
    if (!res.ok) return false;
    const data = await res.json();
    return data?.status === 'ok';
  } catch {
    return false;
  }
}

export function calculateEigen(matrixText) {
  return postJson('/api/eigen', { matrix_text: matrixText });
}

export function diagonalizeMatrix(matrixText) {
  return postJson('/api/diagonalize', { matrix_text: matrixText });
}

export function runPcaAnalysis({ source, csvContent, k }) {
  return postJson('/api/pca', {
    source,
    csv_content: csvContent || null,
    k,
  });
}

export { API_BASE_URL };
