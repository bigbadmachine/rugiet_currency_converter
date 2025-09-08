# Currency Converter Demo

## Quick Start

### 1. Start Backend (Rails API)
```bash
# In project root
bundle install
rails db:migrate
rails server
```
**API runs on:** http://localhost:3000

### 2. Start Frontend (React App)
```bash
# In frontend directory
cd frontend
npm install
npm start
```
**App runs on:** http://localhost:3001

## Demo Features

### Core Functionality
- **Convert currencies** with real-time exchange rates
- **View conversion history** with timestamps and rates used
- **Automatic rate caching** (1-hour cache per currency pair)
- **Error handling** with user-friendly messages

### Technical Approach

**Backend Architecture:**
- **Rails 7 API-only** with SQLite database
- **ExchangeRateService** fetches from Frankfurter API
- **ConversionService** handles business logic
- **1-hour caching** reduces API calls
- **Comprehensive RSpec tests** (53 passing tests)

**Frontend Architecture:**
- **React SPA** with modern hooks
- **Tailwind CSS** for responsive design
- **Axios** for API communication

### API Endpoints
- `POST /api/v1/conversions` - Convert currency
- `GET /api/v1/conversions` - Get history
- `GET /api/v1/conversions/currencies` - Available currencies

## Try It Out

1. **Open** http://localhost:3001
2. **Enter amount** (e.g., 100)
3. **Select currencies** (e.g., USD → EUR)
4. **Click Convert** to see real-time results
5. **View history** on the right panel
