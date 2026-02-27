# Currency Conversion System

A comprehensive currency conversion system built with Rails 7 API backend and React frontend, featuring real-time exchange rates from the Frankfurter API.

## Author
- Scott Shervington
- Senior Software Developer
- sshervin@bellsouth.net

## Features

### Backend (Rails 7 API)
- **Currency Conversion**: Convert amounts between currencies using live exchange rates
- **Rate Caching**: Exchange rates are cached per currency pair for 1 hour to minimize external API calls
- **Conversion History**: All conversion records are stored in the database
- **API Endpoints**:
  - `POST /api/v1/conversions` - Perform currency conversion
  - `GET /api/v1/conversions` - Retrieve recent conversion history
  - `GET /api/v1/conversions/currencies` - Get available currencies


### Frontend (React SPA)
- **Conversion Form**: Interface for inputting amount and selecting currencies
- **Real-time Results**: Display converted amount, exchange rate, and timestamp
- **Conversion History**: View recent conversions with detailed information

## Tech Stack

### Backend
- **Rails 7** (API-only mode)
- **SQLite** database
- **Frankfurter API** for exchange rates
- **HTTParty** for API calls
- **RSpec** for testing

### Frontend
- **React 18**
- **Axios** for API communication
- **Tailwind CSS** for styling

## Getting Started

### Prerequisites
- Ruby 3.2+
- Rails 7.2+
- Node.js 16+
- SQLite3

### Backend Setup

1. **Install dependencies**:
   ```bash
   bundle install
   ```

2. **Setup database**:
   ```bash
   rails db:create
   rails db:migrate
   ```

3. **Run tests**:
   ```bash
   bundle exec rspec
   ```

4. **Start the server**:
   ```bash
   rails server
   ```

   The API will be available at `http://localhost:3000`

### Frontend Setup

1. **Navigate to frontend directory**:
   ```bash
   cd frontend
   ```

2. **Install dependencies**:
   ```bash
   npm install
   ```

3. **Start the development server**:
   ```bash
   PORT=3001 npm start
   ```

   The React app will be available at `http://localhost:3001`

### Running Both Services Together

For development convenience, you can run both the Rails API and React frontend simultaneously using Foreman:

1. **Install Foreman** (if not already installed):
   ```bash
   bundle install
   ```

2. **Start both services**:
   ```bash
   foreman start
   ```

This will start:
- Rails API server at `http://localhost:3000`
- React development server at `http://localhost:3001`

Foreman will display logs from both processes in a single terminal with color-coded output.

**Alternative Foreman commands**:
- `foreman start web` - Run only the Rails server
- `foreman start frontend` - Run only the React frontend
- `foreman start -f Procfile` - Explicitly specify the Procfile

## API Documentation

### POST /api/v1/conversions
Convert currency amount from source to target currency.

**Request Body**:
```json
{
  "amount": 100,
  "source_currency": "USD",
  "target_currency": "EUR"
}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "conversion": {
      "id": 1,
      "amount": 100,
      "source_currency": "USD",
      "target_currency": "EUR",
      "converted_amount": 85.0,
      "created_at": "2025-01-01T12:00:00Z"
    },
    "exchange_rate": {
      "rate": 0.85,
      "fetched_at": "2025-01-01T11:30:00Z"
    }
  }
}
```

### GET /api/v1/conversions
Retrieve recent conversion history.

**Query Parameters**:
- `limit` (optional): Number of conversions to return (default: 10)

**Response**:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "amount": 100,
      "source_currency": "USD",
      "target_currency": "EUR",
      "converted_amount": 85.0,
      "exchange_rate": 0.85,
      "rate_fetched_at": "2025-01-01T11:30:00Z",
      "created_at": "2025-01-01T12:00:00Z"
    }
  ]
}
```

### GET /api/v1/conversions/currencies
Get list of available currencies.

**Response**:
```json
{
  "success": true,
  "data": {
    "USD": "United States Dollar",
    "EUR": "Euro",
    "GBP": "British Pound Sterling"
  }
}
```
