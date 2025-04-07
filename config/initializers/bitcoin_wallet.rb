require 'bitcoin'

# Настройка сети Signet
Bitcoin.chain_params = :signet

# Инициализация кошелька при запуске
Rails.application.config.after_initialize do
  ApplicationWallet.instance
rescue => e
  Rails.logger.error "Failed to initialize wallet: #{e.message}"
end