class CreateConversions < ActiveRecord::Migration[7.2]
  def change
    create_table :conversions do |t|
      t.decimal :amount
      t.string :source_currency
      t.string :target_currency
      t.decimal :converted_amount
      t.references :exchange_rate, null: false, foreign_key: true

      t.timestamps
    end
  end
end
