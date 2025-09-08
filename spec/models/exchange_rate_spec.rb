require 'rails_helper'

RSpec.describe ExchangeRate, type: :model do
  describe 'validations' do
    it 'is valid with valid attributes' do
      exchange_rate = build(:exchange_rate)
      expect(exchange_rate).to be_valid
    end

    it 'is invalid without source_currency' do
      exchange_rate = build(:exchange_rate, source_currency: nil)
      expect(exchange_rate).not_to be_valid
      expect(exchange_rate.errors[:source_currency]).to include("can't be blank")
    end

    it 'is invalid without target_currency' do
      exchange_rate = build(:exchange_rate, target_currency: nil)
      expect(exchange_rate).not_to be_valid
      expect(exchange_rate.errors[:target_currency]).to include("can't be blank")
    end

    it 'is invalid with source_currency not 3 characters' do
      exchange_rate = build(:exchange_rate, source_currency: 'US')
      expect(exchange_rate).not_to be_valid
      expect(exchange_rate.errors[:source_currency]).to include("is the wrong length (should be 3 characters)")
    end

    it 'is invalid with target_currency not 3 characters' do
      exchange_rate = build(:exchange_rate, target_currency: 'EUR')
      exchange_rate.target_currency = 'EU'
      expect(exchange_rate).not_to be_valid
      expect(exchange_rate.errors[:target_currency]).to include("is the wrong length (should be 3 characters)")
    end

    it 'is invalid without rate' do
      exchange_rate = build(:exchange_rate, rate: nil)
      expect(exchange_rate).not_to be_valid
      expect(exchange_rate.errors[:rate]).to include("can't be blank")
    end

    it 'is invalid with rate less than or equal to 0' do
      exchange_rate = build(:exchange_rate, rate: 0)
      expect(exchange_rate).not_to be_valid
      expect(exchange_rate.errors[:rate]).to include("must be greater than 0")
    end

    it 'is invalid without fetched_at' do
      exchange_rate = build(:exchange_rate, fetched_at: nil)
      expect(exchange_rate).not_to be_valid
      expect(exchange_rate.errors[:fetched_at]).to include("can't be blank")
    end

    it 'is invalid with duplicate source_currency and target_currency combination' do
      create(:exchange_rate, source_currency: 'USD', target_currency: 'EUR')
      duplicate = build(:exchange_rate, source_currency: 'USD', target_currency: 'EUR')
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:source_currency]).to include("and target currency combination already exists")
    end
  end

  describe 'scopes' do
    let!(:recent_rate) { create(:exchange_rate, fetched_at: 30.minutes.ago) }
    let!(:old_rate) { create(:exchange_rate, :usd_to_gbp, fetched_at: 2.hours.ago) }

    describe '.recent' do
      it 'returns rates fetched within the last hour' do
        expect(ExchangeRate.recent).to include(recent_rate)
        expect(ExchangeRate.recent).not_to include(old_rate)
      end
    end

    describe '.for_currency_pair' do
      let!(:cad_eur_rate) { create(:exchange_rate, source_currency: 'CAD', target_currency: 'EUR', rate: 0.75, fetched_at: Time.current) }
      let!(:gbp_eur_rate) { create(:exchange_rate, source_currency: 'GBP', target_currency: 'EUR', rate: 1.10, fetched_at: Time.current) }

      it 'returns rates for specific currency pair' do
        expect(ExchangeRate.for_currency_pair('CAD', 'EUR')).to include(cad_eur_rate)
        expect(ExchangeRate.for_currency_pair('GBP', 'EUR')).to include(gbp_eur_rate)
        expect(ExchangeRate.for_currency_pair('CAD', 'EUR')).not_to include(gbp_eur_rate)
      end
    end
  end

  describe '#expired?' do
    it 'returns true for rates older than 1 hour' do
      old_rate = build(:exchange_rate, fetched_at: 2.hours.ago)
      expect(old_rate.expired?).to be true
    end

    it 'returns false for rates within the last hour' do
      recent_rate = build(:exchange_rate, fetched_at: 30.minutes.ago)
      expect(recent_rate.expired?).to be false
    end
  end

  describe '.find_or_fetch_rate' do
    let(:source_currency) { 'USD' }
    let(:target_currency) { 'EUR' }

    context 'when recent rate exists' do
      let!(:recent_rate) { create(:exchange_rate, source_currency: source_currency, target_currency: target_currency, fetched_at: 30.minutes.ago) }

      it 'returns the existing rate' do
        expect(ExchangeRate.find_or_fetch_rate(source_currency, target_currency)).to eq(recent_rate)
      end
    end

    context 'when no recent rate exists' do
      it 'calls ExchangeRateService to fetch new rate' do
        service = instance_double(ExchangeRateService)
        allow(ExchangeRateService).to receive(:new).and_return(service)
        allow(service).to receive(:fetch_rate).with(source_currency, target_currency).and_return(build(:exchange_rate))

        ExchangeRate.find_or_fetch_rate(source_currency, target_currency)
        expect(service).to have_received(:fetch_rate).with(source_currency, target_currency)
      end
    end
  end
end
