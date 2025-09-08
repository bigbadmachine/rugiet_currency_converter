require 'rails_helper'

RSpec.describe ConversionService do
  let(:service) { described_class.new }
  let(:amount) { 100 }
  let(:source_currency) { 'USD' }
  let(:target_currency) { 'EUR' }
  let(:exchange_rate) { create(:exchange_rate, source_currency: source_currency, target_currency: target_currency, rate: 0.85) }

  describe '#convert_currency' do
    before do
      allow(ExchangeRate).to receive(:find_or_fetch_rate).and_return(exchange_rate)
    end

    it 'returns conversion result with correct data' do
      result = service.convert_currency(amount, source_currency, target_currency)

      expect(result[:conversion]).to be_a(Conversion)
      expect(result[:conversion].amount).to eq(amount)
      expect(result[:conversion].source_currency).to eq(source_currency)
      expect(result[:conversion].target_currency).to eq(target_currency)
      expect(result[:conversion].converted_amount).to eq(85.0)
      expect(result[:exchange_rate]).to eq(exchange_rate)
      expect(result[:converted_amount]).to eq(85.0)
      expect(result[:rate_used]).to eq(0.85)
      expect(result[:rate_fetched_at]).to eq(exchange_rate.fetched_at)
    end

    it 'creates a conversion record' do
      expect { service.convert_currency(amount, source_currency, target_currency) }
        .to change(Conversion, :count).by(1)
    end

    it 'calls ExchangeRate.find_or_fetch_rate' do
      allow(ExchangeRate).to receive(:find_or_fetch_rate).and_call_original
      service.convert_currency(amount, source_currency, target_currency)
      expect(ExchangeRate).to have_received(:find_or_fetch_rate).with(source_currency, target_currency).at_least(:once)
    end

    context 'with invalid parameters' do
      it 'raises error for negative amount' do
        expect { service.convert_currency(-100, source_currency, target_currency) }
          .to raise_error(ArgumentError, 'Amount must be a positive number')
      end

      it 'raises error for invalid source currency' do
        expect { service.convert_currency(amount, 'US', target_currency) }
          .to raise_error(ArgumentError, 'Source currency must be a 3-letter code')
      end

      it 'raises error for invalid target currency' do
        expect { service.convert_currency(amount, source_currency, 'EU') }
          .to raise_error(ArgumentError, 'Target currency must be a 3-letter code')
      end

      it 'raises error for same source and target currency' do
        expect { service.convert_currency(amount, source_currency, source_currency) }
          .to raise_error(ArgumentError, 'Source and target currencies cannot be the same')
      end
    end
  end

  describe '#get_conversion_history' do
    let!(:conversion1) { create(:conversion, :recent) }
    let!(:conversion2) { create(:conversion, :usd_to_gbp, :expired) }
    let!(:conversion3) { create(:conversion, :eur_to_usd, :recent) }

    it 'returns recent conversions' do
      result = service.get_conversion_history(2)
      expect(result).to include(conversion1, conversion3)
      expect(result).not_to include(conversion2)
    end

    it 'limits results to specified number' do
      result = service.get_conversion_history(1)
      expect(result.count).to eq(1)
    end

    it 'includes exchange_rate association' do
      result = service.get_conversion_history(1)
      expect(result.first.association(:exchange_rate)).to be_loaded
    end
  end

  describe '#get_available_currencies' do
    let(:currencies) { { 'USD' => 'United States Dollar', 'EUR' => 'Euro' } }

    before do
      allow_any_instance_of(ExchangeRateService).to receive(:fetch_available_currencies).and_return(currencies)
    end

    it 'returns available currencies' do
      result = service.get_available_currencies
      expect(result).to eq(currencies)
    end
  end
end
