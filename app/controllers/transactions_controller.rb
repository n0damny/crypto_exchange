class TransactionsController < ApplicationController
  before_action :set_transaction, only: %i[ show edit update destroy ]

  # GET /transactions/1
  def show
  end

  # GET /transactions/new
  def new
    @transaction = Transaction.new(exchange_rate: fetch_exchange_rate)
    @exchange_rate = @transaction.exchange_rate
  end

  # POST /transactions
  def create
    created = CreateTransaction.call(transaction_params.merge({ exchange_rate: fetch_exchange_rate }))

    @transaction = created.transaction unless created.failure?

    if @transaction&.process_transaction
      # Здесь должна быть реальная отправка BTC, но в демо просто сохраняем
      redirect_to @transaction, notice: "Transaction was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # DELETE /transactions/1
  def destroy
    @transaction.destroy!
    redirect_to transactions_path, notice: "Transaction was successfully destroyed.", status: :see_other
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_transaction
      @transaction = Transaction.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def transaction_params
      params.expect(transaction: %i[amount email to terms_accepted])
    end

    def fetch_exchange_rate
      result = FetchExchangeRate.call
      if result.success?
        result.exchange_rate
      else
        # В случае ошибки API используем запасное значение и логируем ошибку
        Rails.logger.error "Failed to fetch exchange rate: #{result.error}"
      end
    end
end
