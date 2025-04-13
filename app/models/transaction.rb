class Transaction < ApplicationRecord
  validates :amount, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 30 }
  validates :to, presence: true, bitcoin_address: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :btc_amount, :exchange_rate, :exchange_fee, presence: true
  validates :terms_accepted, acceptance: true


  attr_accessor :terms_accepted

  def process_transaction
    return if status != 'Wait'

    txid = ApplicationWallet.instance.send_to(to, btc_amount)

    if txid
      update(txid: txid, status: 'Success')
    else
      update(status: 'Fail')
      false
    end
  end

  def calculate_btc_amount
    return unless amount.present?

    # self.network_fee = 0.000006 # вычитается при отправке в сеть
    self.exchange_fee = amount * ENV.fetch('EXCHANGE_FEE', 0.03).to_f
    self.btc_amount = (amount - exchange_fee) * exchange_rate
  end
end
