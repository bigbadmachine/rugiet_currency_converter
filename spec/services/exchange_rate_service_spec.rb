require 'rails_helper'

RSpec.describe ExchangeRateService do
  let(:service) { described_class.new }
  let(:source_currency) { 'USD' }
  let(:target_currency) { 'EUR' }

  describe '#fetch_rate' do
    let(:api_response) do
      {
        'rates' => { target_currency => 0.85 },
        'base' => source_currency,
        'date' => Date.current.to_s
      }
    end

    before do
      stub_request(:get, "https://api.frankfurter.app/latest?from=#{source_currency}&to=#{target_currency}")
        .to_return(status: 200, body: api_response.to_json, headers: { 'Content-Type' => 'application/json' })
    end

    it 'fetches rate from API and creates new record' do
      result = service.fetch_rate(source_currency, target_currency)

      expect(result).to be_a(ExchangeRate)
      expect(result.source_currency).to eq(source_currency)
      expect(result.target_currency).to eq(target_currency)
      expect(result.rate).to eq(0.85)
      expect(result.fetched_at).to be_within(1.minute).of(Time.current)
    end

    it 'updates existing expired rate' do
      old_rate = create(:exchange_rate, :expired, source_currency: source_currency, target_currency: target_currency, rate: 0.90)

      result = service.fetch_rate(source_currency, target_currency)

      expect(result.id).to eq(old_rate.id)
      expect(result.rate).to eq(0.85)
      expect(result.fetched_at).to be_within(1.minute).of(Time.current)
    end

    context 'when API request fails' do
      before do
        stub_request(:get, "https://api.frankfurter.app/latest?from=#{source_currency}&to=#{target_currency}")
          .to_return(status: 500, body: 'Internal Server Error')
      end

      it 'raises an error' do
        expect { service.fetch_rate(source_currency, target_currency) }
          .to raise_error(StandardError, /Failed to fetch exchange rate/)
      end
    end

    context 'when API returns invalid response' do
      before do
        stub_request(:get, "https://api.frankfurter.app/latest?from=#{source_currency}&to=#{target_currency}")
          .to_return(status: 200, body: { 'rates' => {} }.to_json, headers: { 'Content-Type' => 'application/json' })
      end

      it 'raises an error' do
        expect { service.fetch_rate(source_currency, target_currency) }
          .to raise_error(StandardError, /Rate not found/)
      end
    end
  end

  describe '#fetch_available_currencies' do
    let(:currencies_response) do
      {
        'USD' => 'United States Dollar',
        'EUR' => 'Euro',
        'GBP' => 'British Pound Sterling'
      }
    end

    before do
      stub_request(:get, 'https://api.frankfurter.app/currencies')
        .to_return(status: 200, body: currencies_response.to_json, headers: { 'Content-Type' => 'application/json' })
    end

    it 'returns available currencies' do
      result = service.fetch_available_currencies
      expect(result).to eq(currencies_response)
    end

    context 'when API request fails' do
      before do
        stub_request(:get, 'https://api.frankfurter.app/currencies')
          .to_return(status: 500, body: 'Internal Server Error')
      end

      it 'raises an error' do
        expect { service.fetch_available_currencies }
          .to raise_error(StandardError, /Failed to fetch available currencies/)
      end
    end
  end
end
