import React, { useState, useEffect } from 'react';
import EigenTab from './components/EigenTab';
import DiagonalizeTab from './components/DiagonalizeTab';
import PcaTab from './components/PcaTab';
import AboutTab from './components/AboutTab';
import { checkBackendHealth, API_BASE_URL } from './api/client';
import './App.css';

const TABS = [
  { id: 'eigen', label: 'Eigenvalue Calculator' },
  { id: 'diagonalize', label: 'Matrix Diagonalization' },
  { id: 'pca', label: 'PCA & Dimension Reduction' },
  { id: 'about', label: 'About Project' },
];

export default function App() {
  const [activeTab, setActiveTab] = useState('eigen');
  const [backendOnline, setBackendOnline] = useState(null);

  useEffect(() => {
    let mounted = true;
    checkBackendHealth().then((ok) => {
      if (mounted) setBackendOnline(ok);
    });
    return () => {
      mounted = false;
    };
  }, []);

  return (
    <div className="container-fluid py-3 px-md-4 app-shell">
      <header className="header-banner mb-4">
        <div className="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-2">
          <div>
            <h1 className="h3 fw-bold mb-1">
              Matrix Eigenvalue Analysis and Principal Component Analysis (PCA)
            </h1>
            <p className="mb-0 opacity-90">
              The Master's of Computer Science (1st Year) Mini-Project | React +
              Vite Frontend &amp; R Plumber Mathematical Backend
            </p>
          </div>
          <div className="text-md-end">
            {backendOnline === true && (
              <span className="badge bg-success px-3 py-2">
                R Backend Connected
              </span>
            )}
            {backendOnline === false && (
              <span
                className="badge bg-warning text-dark px-3 py-2"
                title={`Expected at ${API_BASE_URL}`}
              >
                R Backend Offline ({API_BASE_URL})
              </span>
            )}
          </div>
        </div>
      </header>

      <ul className="nav nav-tabs mb-4" role="tablist">
        {TABS.map((tab) => (
          <li className="nav-item" key={tab.id} role="presentation">
            <button
              type="button"
              className={`nav-link fw-medium ${
                activeTab === tab.id ? 'active' : ''
              }`}
              onClick={() => setActiveTab(tab.id)}
            >
              {tab.label}
            </button>
          </li>
        ))}
      </ul>

      <main>
        {activeTab === 'eigen' && <EigenTab />}
        {activeTab === 'diagonalize' && <DiagonalizeTab />}
        {activeTab === 'pca' && <PcaTab />}
        {activeTab === 'about' && <AboutTab />}
      </main>

      <footer className="mt-4 pt-3 border-top text-center text-muted small">
        Matrix Eigenvalue Analysis and Principal Component Analysis (PCA) — The
        Master's of Computer Science | Mini-Project | React + Vite Frontend
        &amp; R Plumber Mathematical Backend
      </footer>
    </div>
  );
}
