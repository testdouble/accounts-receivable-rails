module InvoicesHelper
  def to_money(cents)
    if cents < 100
      "$0.#{cents.to_s.rjust(2, "0")}"
    else
      "$#{cents.to_s.insert(-3, ".")}"
    end
  end
end
