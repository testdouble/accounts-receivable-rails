require "rails_helper"

RSpec.describe CurrencyConverter do
  def stub_feed(response_or_error)
    if response_or_error.is_a?(Exception)
      allow_any_instance_of(Net::HTTP).to receive(:get).and_raise(response_or_error)
    else
      allow_any_instance_of(Net::HTTP).to receive(:get).and_return(response_or_error)
    end
  end

  def http_ok(body)
    response = Net::HTTPOK.new("1.1", "200", "OK")
    allow(response).to receive(:body).and_return(body)
    response
  end

  it "returns the JPY rate from a successful response" do
    stub_feed(http_ok({rates: {JPY: 162.110275}}.to_json))

    expect(described_class.yen_rate).to eq(162.110275)
  end

  describe ".to_yen" do
    it "converts cents to whole yen" do
      expect(described_class.to_yen(100_000, 162.11)).to eq(162_110)
    end

    it "rounds to the nearest whole yen" do
      expect(described_class.to_yen(4000, 162.110275)).to eq(6484)
    end
  end

  it "raises Error on a non-success HTTP status" do
    response = Net::HTTPServiceUnavailable.new("1.1", "503", "Service Unavailable")
    stub_feed(response)

    expect { described_class.yen_rate }.to raise_error(CurrencyConverter::Error, /503/)
  end

  it "raises Error when the response has no JPY rate" do
    stub_feed(http_ok({rates: {EUR: 0.9}}.to_json))

    expect { described_class.yen_rate }.to raise_error(CurrencyConverter::Error, /no JPY rate/)
  end

  it "raises Error when the response is not valid JSON" do
    stub_feed(http_ok("<html>oops</html>"))

    expect { described_class.yen_rate }.to raise_error(CurrencyConverter::Error)
  end

  it "raises Error when the connection times out" do
    stub_feed(Net::OpenTimeout.new("timed out"))

    expect { described_class.yen_rate }.to raise_error(CurrencyConverter::Error, /timed out/)
  end

  it "raises Error when the host can't be reached" do
    stub_feed(SocketError.new("getaddrinfo failed"))

    expect { described_class.yen_rate }.to raise_error(CurrencyConverter::Error, /getaddrinfo/)
  end
end
