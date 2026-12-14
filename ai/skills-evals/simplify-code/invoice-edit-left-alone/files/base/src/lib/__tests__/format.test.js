import { describe, expect, it } from "vitest"
import { formatMoney } from "../format"

describe("formatMoney", () => {
  it("formats cents as Canadian dollars", () => {
    expect(formatMoney(123450)).toBe("$1,234.50")
  })
})
