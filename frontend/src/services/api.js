import axios from 'axios';

const API_BASE_URL = 'http://localhost:3000/api/v1';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

export const currencyAPI = {
  // Get available currencies
  getCurrencies: async () => {
    const response = await api.get('/conversions/currencies');
    return response.data;
  },

  // Convert currency
  convertCurrency: async (amount, sourceCurrency, targetCurrency) => {
    const response = await api.post('/conversions', {
      amount: parseFloat(amount),
      source_currency: sourceCurrency,
      target_currency: targetCurrency,
    });
    return response.data;
  },

  // Get conversion history
  getConversions: async (limit = 10) => {
    const response = await api.get('/conversions', {
      params: { limit },
    });
    return response.data;
  },
};

export default api;

