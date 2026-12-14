module InvoicesHelper
  # 123450 => "$1,234.50"
  def format_money(cents)
    dollars, remainder = cents.divmod(100)
    "$#{dollars.to_s.reverse.scan(/\d{1,3}/).join(",").reverse}.#{remainder.to_s.rjust(2, "0")}"
  end
end
