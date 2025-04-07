class CreateTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :transactions do |t|
      t.decimal :amount, null: false
      t.decimal :btc_amount
      t.string :email, null: false
      t.string :txid, null: false
      t.string :from
      t.string :to, null: false
      t.decimal :exchange_rate, null: false
      t.decimal :exchange_fee, null: false
      t.string :status, null: false, default: 'Wait'

      t.timestamps
    end
  end
end
