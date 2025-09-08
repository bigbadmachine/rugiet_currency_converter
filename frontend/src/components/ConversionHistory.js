import React, { useState, useEffect } from 'react';
import { currencyAPI } from '../services/api';

const ConversionHistory = ({ refreshTrigger }) => {
  const [conversions, setConversions] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const fetchConversions = async () => {
    try {
      const response = await currencyAPI.getConversions(10);
      if (response.success) {
        setConversions(response.data);
        setError('');
      } else {
        setError(response.error || 'Failed to fetch conversion history');
      }
    } catch (err) {
      setError(err.response?.data?.error || 'Failed to fetch conversion history');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchConversions();
  }, [refreshTrigger]);

  if (loading) {
    return (
      <div className="card">
        <h3>Recent Conversions</h3>
        <div className="loading">
          <p>Loading...</p>
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="card">
        <h3>Recent Conversions</h3>
        <div className="error">
          {error}
        </div>
      </div>
    );
  }

  return (
    <div className="card">
      <h3>Recent Conversions</h3>
      
      {conversions.length === 0 ? (
        <p className="loading">No conversions yet. Start by converting some currency!</p>
      ) : (
        <div>
          {conversions.map((conversion) => (
            <div key={conversion.id} className="history-item">
              <div className="history-header">
                <div>
                  <div className="history-amount">
                    {conversion.amount} {conversion.source_currency} →{' '}
                    <span className="history-converted">
                      {parseFloat(conversion.converted_amount).toFixed(2)} {conversion.target_currency}
                    </span>
                  </div>
                  <div className="history-rate">
                    Rate: 1 {conversion.source_currency} = {conversion.exchange_rate} {conversion.target_currency}
                  </div>
                </div>
                <div>
                  <div className="history-time">
                    {new Date(conversion.created_at).toLocaleDateString()}
                  </div>
                  <div className="history-time">
                    {new Date(conversion.created_at).toLocaleTimeString()}
                  </div>
                </div>
              </div>
              <div className="history-time">
                Rate updated: {new Date(conversion.rate_fetched_at).toLocaleString()}
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
};

export default ConversionHistory;
