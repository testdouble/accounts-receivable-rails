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
