class ExchangeRate < ApplicationRecord
  validates :source_currency, presence: true, length: { is: 3 }
  validates :target_currency, presence: true, length: { is: 3 }
  validates :rate, presence: true, numericality: { greater_than: 0 }
  validates :fetched_at, presence: true
  validates :source_currency, uniqueness: { scope: :target_currency, message: "and target currency combination already exists" }

  scope :recent, -> { where("fetched_at > ?", 1.hour.ago) }
  scope :for_currency_pair, ->(source, target) { where(source_currency: source, target_currency: target) }

  def self.find_or_fetch_rate(source_currency, target_currency)
    # Check if we have a recent rate in cache
    recent_rate = recent.for_currency_pair(source_currency, target_currency).first

    if recent_rate
      recent_rate
    else
      # Fetch new rate from API
      ExchangeRateService.new.fetch_rate(source_currency, target_currency)
    end
  end

  def expired?
    fetched_at < 1.hour.ago
  end
end
