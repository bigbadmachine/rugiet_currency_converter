import React, { useState } from 'react';
import ConversionForm from './components/ConversionForm';
import ConversionResult from './components/ConversionResult';
import ConversionHistory from './components/ConversionHistory';
import './App.css';

function App() {
  const [conversionResult, setConversionResult] = useState(null);
  const [refreshTrigger, setRefreshTrigger] = useState(0);

  const handleConversionSuccess = (result) => {
    setConversionResult(result);
    // Trigger refresh of conversion history
    setRefreshTrigger(prev => prev + 1);
  };

  return (
    <div className="container">
      <header className="header">
        <h1>Currency Converter</h1>
        <p>Convert currencies with real-time exchange rates powered by Frankfurter API</p>
      </header>

      <div className="grid">
        <div>
          <ConversionForm onConversionSuccess={handleConversionSuccess} />
          <ConversionResult result={conversionResult} />
        </div>
        
        <div>
          <ConversionHistory refreshTrigger={refreshTrigger} />
        </div>
      </div>

      <footer className="footer">
        <p>
          Built with Rails 7 API + React | Exchange rates provided by{' '}
          <a 
            href="https://frankfurter.dev" 
            target="_blank" 
            rel="noopener noreferrer"
          >
            Frankfurter API
          </a>
        </p>
      </footer>
    </div>
  );
}

export default App;
