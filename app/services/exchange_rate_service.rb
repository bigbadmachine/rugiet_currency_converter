class ExchangeRateService
  include HTTParty
  base_uri "https://api.frankfurter.app"

  def initialize
    @options = { timeout: 10 }
  end

  def fetch_rate(source_currency, target_currency)
    begin
      # # Check if we have a recent rate in the database (within last hour)
      # recent_rate = ExchangeRate.where(
      #   source_currency: source_currency,
      #   target_currency: target_currency
      # ).where("fetched_at > ?", 1.hour.ago).first

      # return recent_rate if recent_rate

      # # If no recent rate, fetch from API
      response = self.class.get("/latest?from=#{source_currency}&to=#{target_currency}", @options)

      if response.success?
        rate_data = response.parsed_response
        rate = rate_data["rates"][target_currency]

        if rate
          # Create or update exchange rate record
          exchange_rate = ExchangeRate.find_or_initialize_by(
            source_currency: source_currency,
            target_currency: target_currency
          )

          exchange_rate.assign_attributes(
            rate: rate,
            fetched_at: Time.current
          )

          exchange_rate.save!
          exchange_rate
        else
          raise StandardError, "Rate not found for #{source_currency} to #{target_currency}"
        end
      else
        raise StandardError, "API request failed: #{response.code} - #{response.message}"
      end
    rescue StandardError => e
      Rails.logger.error "ExchangeRateService error: #{e.message}"
      raise StandardError, "Failed to fetch exchange rate: #{e.message}"
    end
  end

  def fetch_available_currencies
    begin
      response = self.class.get("/currencies", @options)

      if response.success?
        response.parsed_response
      else
        raise StandardError, "API request failed: #{response.code} - #{response.message}"
      end
    rescue StandardError => e
      Rails.logger.error "ExchangeRateService error: #{e.message}"
      raise StandardError, "Failed to fetch available currencies: #{e.message}"
    end
  end
end
