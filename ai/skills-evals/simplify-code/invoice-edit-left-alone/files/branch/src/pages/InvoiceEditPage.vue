<script setup>
import { onBeforeUnmount, ref } from "vue"
import { useRoute, useRouter } from "vue-router"
import { apiFetch } from "@/api"
import { useToast } from "@/composables/useToast"
import { formatMoney } from "@/lib/format"
import InvoiceForm from "@/components/InvoiceForm.vue"

const route = useRoute()
const router = useRouter()
const toast = useToast()

const invoice = ref(null)
const error = ref(null)
const saving = ref(false)

// Reached by URL, so the invoice is loaded here; abort if the user leaves first.
const controller = new AbortController()
onBeforeUnmount(() => controller.abort())

apiFetch(`/invoices/${route.params.id}`, { signal: controller.signal })
  .then((data) => {
    invoice.value = data
  })
  .catch((e) => {
    if (e.name !== "AbortError") error.value = e.message
  })

async function save(changes) {
  saving.value = true
  error.value = null
  try {
    invoice.value = await apiFetch(`/invoices/${invoice.value.id}`, {
      method: "PATCH",
      body: JSON.stringify(changes),
    })
  } catch (e) {
    error.value = e.message
  } finally {
    saving.value = false
  }
}

async function emailToClient() {
  error.value = null
  try {
    await apiFetch(`/invoices/${invoice.value.id}/deliveries`, { method: "POST" })
    toast.success(`Invoice emailed to ${invoice.value.clientEmail}`)
  } catch (e) {
    error.value = e.message
  }
}
</script>

<template>
  <main class="page">
    <p v-if="error" role="alert" class="page__error">{{ error }}</p>
    <p v-else-if="!invoice">Loading…</p>
    <template v-if="invoice">
      <header class="page__header">
        <h1>Invoice {{ invoice.number }} · {{ formatMoney(invoice.totalCents) }}</h1>
        <button type="button" @click="emailToClient">Email to client</button>
      </header>
      <InvoiceForm
        :invoice="invoice"
        :saving="saving"
        @save="save"
        @cancel="router.push({ name: 'invoices' })"
      />
    </template>
  </main>
</template>
