import { mount } from "@vue/test-utils"
import { describe, expect, it } from "vitest"
import InvoiceForm from "../InvoiceForm.vue"

const invoice = { id: 7, memo: "March work", dueOn: "2026-04-01" }

describe("InvoiceForm", () => {
  it("emits the edited draft and leaves the invoice untouched", async () => {
    const wrapper = mount(InvoiceForm, { props: { invoice } })

    await wrapper.find("textarea").setValue("March and April work")
    await wrapper.find("form").trigger("submit")

    expect(wrapper.emitted("save")[0][0]).toEqual({ memo: "March and April work", dueOn: "2026-04-01" })
    expect(invoice.memo).toBe("March work")
  })

  it("emits cancel without saving", async () => {
    const wrapper = mount(InvoiceForm, { props: { invoice } })

    await wrapper.find("button[type=button]").trigger("click")

    expect(wrapper.emitted("cancel")).toHaveLength(1)
    expect(wrapper.emitted("save")).toBeUndefined()
  })
})
