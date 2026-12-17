require "net/http"
require "json"

class CurrencyConverter
  class Error < StandardError; end

  # Free public rate feed (no API key). Attribution is required by the provider's terms.
  RATES_URL = URI("https://open.er-api.com/v6/latest/USD")

  # Yen per 1 USD, fetched on every call (no cache).
  # Converts USD cents to whole yen. Rounding happens per unit price, before quantity is applied.
  def self.to_yen(cents, yen_rate)
    (cents * yen_rate / 100.0).round
  end

  def self.yen_rate
    fetch_yen_rate
  end

  def self.fetch_yen_rate
    http = Net::HTTP.new(RATES_URL.host, RATES_URL.port)
    http.use_ssl = true
    http.open_timeout = 5
    http.read_timeout = 5

    response = http.get(RATES_URL.request_uri)
    raise Error, "rate service returned HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    rate = JSON.parse(response.body).dig("rates", "JPY")
    raise Error, "rate service had no JPY rate" unless rate.is_a?(Numeric)

    rate.to_f
  rescue Error
    raise
  rescue StandardError => e
    raise Error, e.message
  end
end
