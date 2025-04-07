class ApplicationWallet
  include Singleton
  include Bitcoin

  NETWORK_FEE = ENV.fetch('NETWORK_FEE', 0.000006).to_f
  KEY_FILE = Rails.root.join('tmp', 'private_key.wif') # TODO переложить в credentials
  # Используем публичный API для получения UTXO и транслирования TX
  TX_BROADCAST_URL = "https://mempool.space/signet/api"

  attr_reader :key, :address, :balance

  def initialize
    load_wallet
  end

  def send_to(to_address, amount)
    tx_hex = build_transaction(to_address, amount)
    txid = broadcast_transaction(tx_hex)
    txid
  rescue => e
    Rails.logger.error "Failed to send transaction: #{e.message}"
    nil
  end

  def get_balance
    utxos = fetch_utxos
    @balance = utxos.sum { |utxo| utxo['value'] }
    { satoshis: balance, btc: balance / 100_000_000.0 }
  end

  # private

  def generate_or_load_key
    if File.exist?(KEY_FILE)
      wif_key = File.read(KEY_FILE).strip
      Bitcoin::Key.from_wif(wif_key)
    else
      key = Bitcoin::Key.generate
      File.write(KEY_FILE, key.to_wif)
      Rails.logger.info "Created new wallet: #{key.to_p2wpkh}"
      key
    end
  end

  def load_wallet
    @key = generate_or_load_key
    @address = @key.to_p2wpkh
  end

  def build_transaction(to_address, amount)
    utxos = fetch_utxos
    total_amount = amount + NETWORK_FEE
    script_pubkey_to = Bitcoin::Script.parse_from_addr(to_address)
    script_pubkey_from = Bitcoin::Script.parse_from_addr(address)

    tx = Bitcoin::Tx.new
    tx.version = 1

    utxos.each do |utxo|
      tx.in << Bitcoin::TxIn.new(out_point: Bitcoin::OutPoint.from_txid(utxo['txid'], utxo['vout']))
      break if tx.in.sum { |i| find_utxo(utxos, i)['value'] } >= total_amount
    end

    tx.out << Bitcoin::TxOut.new(
      value: (amount * 100_000_000).to_i,
      script_pubkey: script_pubkey_to
    )

    if change = calculate_change(utxos, total_amount)
      tx.out << Bitcoin::TxOut.new(
        value: (change * 100_000_000).to_i,
        script_pubkey: script_pubkey_from
      )
    end

    tx.in.each_with_index do |input, index|
      sighash = tx.sighash_for_input(
        index,
        script_pubkey_from,
        sig_version: :witness_v0,
        amount: (find_utxo(utxos, input)['value']).to_i
      )

      sig = key.sign(sighash) + [Bitcoin::SIGHASH_TYPE[:all]].pack('C')
      input.script_witness = Bitcoin::ScriptWitness.new
      input.script_witness.stack << sig << key.pubkey.htb
    end

    tx.to_hex
  end

  def find_utxo(utxos, tx_in)
    utxos.find { |u| u['txid'] == tx_in.out_point.txid && u['vout'] == tx_in.out_point.index }
  end

  def fetch_utxos
    response = HTTParty.get("#{TX_BROADCAST_URL}/address/#{address}/utxo")
    response.parsed_response
  rescue => e
    Rails.logger.error "Failed to fetch UTXOs: #{e.message}"
    []
  end

  def calculate_change(utxos, total_amount)
    available = utxos.sum { |u| u['value'].to_f / 100_000_000 } - total_amount
    available.positive? ? available : nil
  end

  def broadcast_transaction(tx_hex)
    response = HTTParty.post(
      "#{TX_BROADCAST_URL}/tx",
      body: tx_hex,
      headers: { 'Content-Type' => 'text/plain' }
    )
    response.body
  end
end