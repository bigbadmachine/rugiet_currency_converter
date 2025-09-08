FactoryBot.define do
  factory :conversion do
    amount { 100 }
    source_currency { 'USD' }
    target_currency { 'EUR' }
    converted_amount { 85 }
    association :exchange_rate

    trait :usd_to_gbp do
      source_currency { 'USD' }
      target_currency { 'GBP' }
      amount { 100 }
      converted_amount { 78 }
      association :exchange_rate, :usd_to_gbp
    end

    trait :eur_to_usd do
      source_currency { 'EUR' }
      target_currency { 'USD' }
      amount { 100 }
      converted_amount { 118 }
      association :exchange_rate, :eur_to_usd
    end

    trait :recent do
      created_at { 10.minutes.ago }
    end

    trait :expired do
      created_at { 2.hours.ago }
    end
  end
end
