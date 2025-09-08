import React, { useState, useEffect } from 'react';
import { currencyAPI } from '../services/api';

const ConversionForm = ({ onConversionSuccess }) => {
  const [amount, setAmount] = useState('');
  const [sourceCurrency, setSourceCurrency] = useState('USD');
  const [targetCurrency, setTargetCurrency] = useState('EUR');
  const [currencies, setCurrencies] = useState({});
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    const fetchCurrencies = async () => {
      try {
        const response = await currencyAPI.getCurrencies();
        if (response.success) {
          setCurrencies(response.data);
        }
      } catch (err) {
        console.error('Failed to fetch currencies:', err);
      }
    };

    fetchCurrencies();
  }, []);

  const handleSubmit = async (e) => {
    e.preventDefault();
    
    if (!amount || parseFloat(amount) <= 0) {
      setError('Please enter a valid amount');
      return;
    }

    if (sourceCurrency === targetCurrency) {
      setError('Source and target currencies must be different');
      return;
    }

    setLoading(true);
    setError('');

    try {
      const response = await currencyAPI.convertCurrency(amount, sourceCurrency, targetCurrency);
      
      if (response.success) {
        onConversionSuccess(response.data);
        setAmount('');
        setError('');
      } else {
        setError(response.error || 'Conversion failed');
      }
    } catch (err) {
      setError(err.response?.data?.error || 'Failed to convert currency');
    } finally {
      setLoading(false);
    }
  };

  const currencyOptions = Object.entries(currencies).map(([code, name]) => (
    <option key={code} value={code}>
      {code} - {name}
    </option>
  ));

  return (
    <div className="card">
      <h2>Currency Converter</h2>
      
      <form onSubmit={handleSubmit}>
        <div className="form-group">
          <label htmlFor="amount">Amount</label>
          <input
            type="number"
            id="amount"
            value={amount}
            onChange={(e) => setAmount(e.target.value)}
            placeholder="Enter amount"
            min="0"
            step="0.01"
            required
          />
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '20px' }}>
          <div className="form-group">
            <label htmlFor="sourceCurrency">From Currency</label>
            <select
              id="sourceCurrency"
              value={sourceCurrency}
              onChange={(e) => setSourceCurrency(e.target.value)}
            >
              {currencyOptions}
            </select>
          </div>

          <div className="form-group">
            <label htmlFor="targetCurrency">To Currency</label>
            <select
              id="targetCurrency"
              value={targetCurrency}
              onChange={(e) => setTargetCurrency(e.target.value)}
            >
              {currencyOptions}
            </select>
          </div>
        </div>

        {error && (
          <div className="error">
            {error}
          </div>
        )}

        <button
          type="submit"
          disabled={loading}
          className="btn"
        >
          {loading ? 'Converting...' : 'Convert Currency'}
        </button>
      </form>
    </div>
  );
};

export default ConversionForm;
