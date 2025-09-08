class Conversion < ApplicationRecord
  belongs_to :exchange_rate

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :source_currency, presence: true, length: { is: 3 }
  validates :target_currency, presence: true, length: { is: 3 }
  validates :converted_amount, presence: true, numericality: { greater_than: 0 }

  scope :recent, -> { order(created_at: :desc).limit(10) }

  def self.create_conversion(amount, source_currency, target_currency)
    # Get or fetch exchange rate
    exchange_rate = ExchangeRate.find_or_fetch_rate(source_currency, target_currency)

    # Calculate converted amount
    converted_amount = amount * exchange_rate.rate

    # Create conversion record
    create!(
      amount: amount,
      source_currency: source_currency,
      target_currency: target_currency,
      converted_amount: converted_amount,
      exchange_rate: exchange_rate
    )
  end
end
