module InvoicesHelper
  # Formats cents in the given currency. JPY shows the unit price in whole yen.
  def money(cents, currency = "USD", yen_rate = nil)
    return to_money(cents) unless currency == "JPY" && yen_rate

    "#{CurrencyConverter.to_yen(cents, yen_rate)}¥"
  end

  # Subtotal for a line: the unit price is rounded to whole yen first, then multiplied by quantity.
  def line_total(cents, quantity, currency, yen_rate)
    return to_money(cents * quantity) unless currency == "JPY" && yen_rate

    "#{CurrencyConverter.to_yen(cents, yen_rate) * quantity}¥"
  end

  # Grand total. In yen it's the sum of the rounded line subtotals, computed in the controller.
  def invoice_total(usd_total_cents, yen_total, currency, yen_rate)
    return to_money(usd_total_cents) unless currency == "JPY" && yen_rate

    "#{yen_total}¥"
  end

  def to_money(cents)
    if cents < 100
      "$0.#{cents.to_s.rjust(2, "0")}"
    else
      "$#{cents.to_s.insert(-3, ".")}"
    end
  end
end
