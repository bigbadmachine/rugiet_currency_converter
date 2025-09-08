class ConversionService
  def initialize
    @exchange_rate_service = ExchangeRateService.new
  end

  def convert_currency(amount, source_currency, target_currency)
    # Validate input parameters
    validate_conversion_params(amount, source_currency, target_currency)

    # Get or fetch exchange rate
    exchange_rate = ExchangeRate.find_or_fetch_rate(source_currency, target_currency)

    # Calculate converted amount
    converted_amount = amount * exchange_rate.rate

    # Create conversion record
    conversion = Conversion.create_conversion(amount, source_currency, target_currency)

    # Return conversion result
    {
      conversion: conversion,
      exchange_rate: exchange_rate,
      converted_amount: converted_amount,
      rate_used: exchange_rate.rate,
      rate_fetched_at: exchange_rate.fetched_at
    }
  end

  def get_conversion_history(limit = 10)
    Conversion.recent.limit(limit).includes(:exchange_rate)
  end

  def get_available_currencies
    @exchange_rate_service.fetch_available_currencies
  end

  private

  def validate_conversion_params(amount, source_currency, target_currency)
    raise ArgumentError, "Amount must be a positive number" unless amount.is_a?(Numeric) && amount > 0
    raise ArgumentError, "Source currency must be a 3-letter code" unless source_currency.is_a?(String) && source_currency.length == 3
    raise ArgumentError, "Target currency must be a 3-letter code" unless target_currency.is_a?(String) && target_currency.length == 3
    raise ArgumentError, "Source and target currencies cannot be the same" if source_currency == target_currency
  end
end

