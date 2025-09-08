import React from 'react';

const ConversionResult = ({ result }) => {
  if (!result) {
    return null;
  }

  const { conversion, exchange_rate } = result;

  return (
    <div className="success">
      <h3>Conversion Result</h3>
      
      <div className="result-grid">
        <div>
          <div className="result-item">
            <span className="label">Amount:</span>
            <span className="value">{conversion.amount} {conversion.source_currency}</span>
          </div>
          <div className="result-item">
            <span className="label">Converted Amount:</span>
            <span className="value highlight">
              {parseFloat(conversion.converted_amount).toFixed(2)} {conversion.target_currency}
            </span>
          </div>
        </div>
        
        <div>
          <div className="result-item">
            <span className="label">Exchange Rate:</span>
            <span className="value">1 {conversion.source_currency} = {exchange_rate.rate} {conversion.target_currency}</span>
          </div>
          <div className="result-item">
            <span className="label">Rate Updated:</span>
            <span className="value">
              {new Date(exchange_rate.fetched_at).toLocaleString()}
            </span>
          </div>
        </div>
      </div>
    </div>
  );
};

export default ConversionResult;
