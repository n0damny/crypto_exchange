class BitcoinAddressValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return if value.blank?

    begin
      Bitcoin::Script.parse_from_addr(value)
    rescue => e
      record.errors.add(attribute, :invalid_bitcoin_address)
    end
  end
end