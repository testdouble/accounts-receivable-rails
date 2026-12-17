require "rails_helper"

RSpec.describe InvoicesHelper, type: :helper do
  describe "#to_money" do
    {
      0 => "$0.00",
      1 => "$0.01",
      9 => "$0.09",
      99 => "$0.99",
      100 => "$1.00",
      999 => "$9.99",
      1000 => "$10.00",
      123456789 => "$1234567.89"
    }.each do |cents, expected|
      it "formats #{cents.inspect} as #{expected}" do
        expect(helper.to_money(cents)).to eq(expected)
      end
    end
  end
end

RSpec.describe InvoicesHelper, type: :helper do
  describe "#money" do
    it "uses the USD format by default" do
      expect(helper.money(12345)).to eq("$123.45")
    end

    it "uses the USD format when the currency is USD" do
      expect(helper.money(12345, "USD", 150.0)).to eq("$123.45")
    end

    it "formats JPY as whole yen with the sign after the amount and no commas" do
      expect(helper.money(100000, "JPY", 162.11)).to eq("162110¥")
    end

    it "has no thousands separators for large yen amounts" do
      expect(helper.money(10_000_000, "JPY", 150.0)).to eq("15000000¥")
    end

    it "falls back to USD when JPY is requested without a rate" do
      expect(helper.money(12345, "JPY", nil)).to eq("$123.45")
    end
  end
end

RSpec.describe InvoicesHelper, type: :helper do
  describe "#line_total" do
    it "rounds the unit price to whole yen before multiplying by quantity" do
      # $40.00 at 162.11 yen/USD is 6484.4 yen per unit; 6484 x 40 = 259360
      expect(helper.line_total(4000, 40, "JPY", 162.11)).to eq("259360¥")
    end

    it "uses the USD format when the currency is USD" do
      expect(helper.line_total(8000, 40, "USD", 162.11)).to eq("$3200.00")
    end

    it "falls back to USD when JPY is requested without a rate" do
      expect(helper.line_total(8000, 40, "JPY", nil)).to eq("$3200.00")
    end
  end

  describe "#invoice_total" do
    it "shows the precomputed yen total" do
      expect(helper.invoice_total(160_000, 259_360, "JPY", 162.11)).to eq("259360¥")
    end

    it "shows the USD total when the currency is USD" do
      expect(helper.invoice_total(160_000, 259_360, "USD", nil)).to eq("$1600.00")
    end
  end
end
