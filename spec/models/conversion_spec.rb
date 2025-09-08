require 'rails_helper'

RSpec.describe Conversion, type: :model do
  describe 'validations' do
    it 'is valid with valid attributes' do
      conversion = build(:conversion)
      expect(conversion).to be_valid
    end

    it 'is invalid without amount' do
      conversion = build(:conversion, amount: nil)
      expect(conversion).not_to be_valid
      expect(conversion.errors[:amount]).to include("can't be blank")
    end

    it 'is invalid with amount less than or equal to 0' do
      conversion = build(:conversion, amount: 0)
      expect(conversion).not_to be_valid
      expect(conversion.errors[:amount]).to include("must be greater than 0")
    end

    it 'is invalid without source_currency' do
      conversion = build(:conversion, source_currency: nil)
      expect(conversion).not_to be_valid
      expect(conversion.errors[:source_currency]).to include("can't be blank")
    end

    it 'is invalid without target_currency' do
      conversion = build(:conversion, target_currency: nil)
      expect(conversion).not_to be_valid
      expect(conversion.errors[:target_currency]).to include("can't be blank")
    end

    it 'is invalid with source_currency not 3 characters' do
      conversion = build(:conversion, source_currency: 'US')
      expect(conversion).not_to be_valid
      expect(conversion.errors[:source_currency]).to include("is the wrong length (should be 3 characters)")
    end

    it 'is invalid with target_currency not 3 characters' do
      conversion = build(:conversion, target_currency: 'EU')
      expect(conversion).not_to be_valid
      expect(conversion.errors[:target_currency]).to include("is the wrong length (should be 3 characters)")
    end

    it 'is invalid without converted_amount' do
      conversion = build(:conversion, converted_amount: nil)
      expect(conversion).not_to be_valid
      expect(conversion.errors[:converted_amount]).to include("can't be blank")
    end

    it 'is invalid with converted_amount less than or equal to 0' do
      conversion = build(:conversion, converted_amount: 0)
      expect(conversion).not_to be_valid
      expect(conversion.errors[:converted_amount]).to include("must be greater than 0")
    end

    it 'belongs to an exchange_rate' do
      conversion = build(:conversion, exchange_rate: nil)
      expect(conversion).not_to be_valid
      expect(conversion.errors[:exchange_rate]).to include("must exist")
    end
  end

  describe 'scopes' do
    let!(:conversion1) { create(:conversion, created_at: 1.hour.ago) }
    let!(:conversion2) { create(:conversion, :usd_to_gbp, created_at: 30.minutes.ago) }
    let!(:conversion3) { create(:conversion, :eur_to_usd, created_at: 10.minutes.ago) }

    describe '.recent' do
      it 'returns conversions ordered by created_at desc and limited to 10' do
        recent_conversions = Conversion.recent
        expect(recent_conversions.first).to eq(conversion3)
        expect(recent_conversions.second).to eq(conversion2)
        expect(recent_conversions.third).to eq(conversion1)
      end
    end
  end

  describe '.create_conversion' do
    let(:amount) { 100 }
    let(:source_currency) { 'USD' }
    let(:target_currency) { 'EUR' }
    let(:exchange_rate) { create(:exchange_rate, source_currency: source_currency, target_currency: target_currency, rate: 0.85) }

    before do
      allow(ExchangeRate).to receive(:find_or_fetch_rate).and_return(exchange_rate)
    end

    it 'creates a conversion with correct attributes' do
      conversion = Conversion.create_conversion(amount, source_currency, target_currency)

      expect(conversion.amount).to eq(amount)
      expect(conversion.source_currency).to eq(source_currency)
      expect(conversion.target_currency).to eq(target_currency)
      expect(conversion.converted_amount).to eq(85.0) # 100 * 0.85
      expect(conversion.exchange_rate).to eq(exchange_rate)
    end

    it 'calls ExchangeRate.find_or_fetch_rate' do
      Conversion.create_conversion(amount, source_currency, target_currency)
      expect(ExchangeRate).to have_received(:find_or_fetch_rate).with(source_currency, target_currency)
    end

    it 'calculates converted_amount correctly' do
      conversion = Conversion.create_conversion(amount, source_currency, target_currency)
      expected_amount = amount * exchange_rate.rate
      expect(conversion.converted_amount).to eq(expected_amount)
    end
  end
end
