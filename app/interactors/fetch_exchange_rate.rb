class FetchExchangeRate
  include Interactor

  # Можно использовать разные API провайдеры
  API_PROVIDERS = {
    binance: 'https://api.binance.com/api/v3/ticker/price?symbol=BTCUSDT',
    jsdelivr: 'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/usdt.json'
  }

  def call
    context.provider ||= :jsdelivr # провайдер по умолчанию
    context.exchange_rate = Rails.cache.fetch(cache_key, expires_in: 1.hour) do
      fetch_rate_from_api(context.provider)
    end

    # Если не удалось получить курс, завершаем с ошибкой
    context.fail!(error: "Failed to fetch exchange rate") unless context.exchange_rate
  rescue StandardError => e
    context.fail!(error: e.message)
  end

  private

  def fetch_rate_from_api(provider)
    case provider.to_sym
    when :jsdelivr
      fetch_from_jsdelivr
    when :binance
      fetch_from_binance
    else
      raise "Unknown provider: #{provider}"
    end
  end

  def fetch_from_binance
    response = HTTParty.get(API_PROVIDERS[:binance])
    rate = response.parsed_response['price']
    rate ? 1.0 / rate.to_f : nil
  end

  def fetch_from_jsdelivr
    response = HTTParty.get(API_PROVIDERS[:jsdelivr])
    rate = response.parsed_response['usdt']['btc']
    rate ? rate.to_f : nil
  end

  def cache_key
    "exchange_rate_#{context.provider}"
  end
end