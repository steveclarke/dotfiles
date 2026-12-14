const money = new Intl.NumberFormat("en-CA", { style: "currency", currency: "CAD" })

export function formatMoney(cents) {
  return money.format(cents / 100)
}
