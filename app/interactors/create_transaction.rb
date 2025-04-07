class CreateTransaction
  include Interactor

  def call
    debugger
    context.transaction = Transaction.new(context.to_h)
    context.transaction.from = ApplicationWallet.instance.address
    context.transaction.calculate_btc_amount
    context.transaction.save or context.fail!
  end
end