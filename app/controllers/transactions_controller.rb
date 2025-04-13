class TransactionsController < ApplicationController
  before_action :set_transaction, only: %i[ show edit ]

  # GET /transactions/1
  def show
  end

  # GET /transactions/new
  def new
    @transaction = Transaction.new(exchange_rate: fetch_exchange_rate)
  end

  # POST /transactions
  def create
    created = CreateTransaction.call(transaction_params.merge({ exchange_rate: fetch_exchange_rate }))

    @transaction = created.transaction# unless created.failure?

    if created.success? && @transaction&.process_transaction
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.redirect_to(transaction_path(@transaction)) }
      end
    else
      @transaction.exchange_rate = fetch_exchange_rate
      render :new, status: :unprocessable_entity
    end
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
        Rails.logger.error "Failed to fetch exchange rate: #{result.error}"
      end
    end
end
