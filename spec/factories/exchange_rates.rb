FactoryBot.define do
  factory :exchange_rate do
    source_currency { 'USD' }
    target_currency { 'EUR' }
    rate { 0.85 }
    fetched_at { Time.current }

    trait :recent do
      fetched_at { 30.minutes.ago }
    end

    trait :expired do
      fetched_at { 2.hours.ago }
    end

    trait :usd_to_gbp do
      source_currency { 'USD' }
      target_currency { 'GBP' }
      rate { 0.78 }
    end

    trait :eur_to_usd do
      source_currency { 'EUR' }
      target_currency { 'USD' }
      rate { 1.18 }
    end
  end
end
