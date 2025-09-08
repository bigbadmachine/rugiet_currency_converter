require 'rails_helper'

RSpec.describe 'Api::V1::Conversions', type: :request do
  let(:valid_params) do
    {
      amount: 100,
      source_currency: 'USD',
      target_currency: 'EUR'
    }
  end

  let(:invalid_params) do
    {
      amount: -100,
      source_currency: 'US',
      target_currency: 'EU'
    }
  end

  describe 'POST /api/v1/conversions' do
    let(:exchange_rate) { create(:exchange_rate, source_currency: 'USD', target_currency: 'EUR', rate: 0.85) }
    let(:conversion_result) do
      {
        conversion: double('Conversion', id: 1, amount: 100, source_currency: 'USD', target_currency: 'EUR', converted_amount: 85.0, created_at: Time.current),
        exchange_rate: exchange_rate,
        converted_amount: 85.0,
        rate_used: 0.85,
        rate_fetched_at: exchange_rate.fetched_at
      }
    end

    before do
      allow_any_instance_of(ConversionService).to receive(:convert_currency).and_return(conversion_result)
    end

    context 'with valid parameters' do
      it 'creates a conversion and returns success response' do
        post '/api/v1/conversions', params: valid_params

        expect(response).to have_http_status(:created)
        expect(JSON.parse(response.body)).to include(
          'success' => true,
          'data' => hash_including(
            'conversion' => hash_including(
              'amount' => 100,
              'source_currency' => 'USD',
              'target_currency' => 'EUR',
              'converted_amount' => 85.0
            ),
            'exchange_rate' => hash_including(
              'rate' => 0.85
            )
          )
        )
      end
    end

    context 'with invalid parameters' do
      before do
        allow_any_instance_of(ConversionService).to receive(:convert_currency)
          .and_raise(ArgumentError, 'Amount must be a positive number')
      end

      it 'returns error response' do
        post '/api/v1/conversions', params: invalid_params

        expect(response).to have_http_status(:bad_request)
        expect(JSON.parse(response.body)).to include(
          'success' => false,
          'error' => 'Amount must be a positive number'
        )
      end
    end

    context 'when conversion service fails' do
      before do
        allow_any_instance_of(ConversionService).to receive(:convert_currency)
          .and_raise(StandardError, 'Service unavailable')
      end

      it 'returns error response' do
        post '/api/v1/conversions', params: valid_params

        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to include(
          'success' => false,
          'error' => 'Conversion failed: Service unavailable'
        )
      end
    end
  end

  describe 'GET /api/v1/conversions' do
    let!(:conversion1) { create(:conversion, :recent, amount: 100, source_currency: 'USD', target_currency: 'EUR', converted_amount: 85) }
    let!(:conversion2) { create(:conversion, :usd_to_gbp, :expired, amount: 200, converted_amount: 250) }

    before do
      allow_any_instance_of(ConversionService).to receive(:get_conversion_history)
        .and_return([ conversion1, conversion2 ])
    end

    it 'returns conversion history' do
      get '/api/v1/conversions'

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to include(
        'success' => true,
        'data' => array_including(
          hash_including(
            'amount' => '100.0',
            'source_currency' => 'USD',
            'target_currency' => 'EUR',
            'converted_amount' => '85.0'
          )
        )
      )
    end

    it 'accepts limit parameter' do
      allow_any_instance_of(ConversionService).to receive(:get_conversion_history)
        .with('1').and_return([ conversion1 ])

      get '/api/v1/conversions', params: { limit: 1 }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['data'].count).to eq(1)
    end
  end

  describe 'GET /api/v1/conversions/currencies' do
    let(:currencies) { { 'USD' => 'United States Dollar', 'EUR' => 'Euro', 'GBP' => 'British Pound Sterling' } }

    before do
      allow_any_instance_of(ConversionService).to receive(:get_available_currencies)
        .and_return(currencies)
    end

    it 'returns available currencies' do
      get '/api/v1/conversions/currencies'

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to include(
        'success' => true,
        'data' => currencies
      )
    end

    context 'when service fails' do
      before do
        allow_any_instance_of(ConversionService).to receive(:get_available_currencies)
          .and_raise(StandardError, 'Service unavailable')
      end

      it 'returns error response' do
        get '/api/v1/conversions/currencies'

        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to include(
          'success' => false,
          'error' => 'Failed to fetch available currencies: Service unavailable'
        )
      end
    end
  end
end
