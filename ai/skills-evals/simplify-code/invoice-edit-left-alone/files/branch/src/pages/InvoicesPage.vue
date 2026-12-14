<script setup>
import { onBeforeUnmount, ref } from "vue"
import { apiFetch } from "@/api"
import { formatMoney } from "@/lib/format"

const invoices = ref(null)
const error = ref(null)

// Reached by URL, so the list is loaded here; abort if the user leaves first.
const controller = new AbortController()
onBeforeUnmount(() => controller.abort())

apiFetch("/invoices", { signal: controller.signal })
  .then((data) => {
    invoices.value = data
  })
  .catch((e) => {
    if (e.name !== "AbortError") error.value = e.message
  })
</script>

<template>
  <main class="page">
    <h1>Invoices</h1>
    <p v-if="error" role="alert" class="page__error">{{ error }}</p>
    <p v-else-if="!invoices">Loading…</p>
    <table v-else class="invoices">
      <tr v-for="invoice in invoices" :key="invoice.id">
        <td>{{ invoice.number }}</td>
        <td>{{ invoice.clientName }}</td>
        <td>{{ formatMoney(invoice.totalCents) }}</td>
        <td>{{ invoice.dueOn }}</td>
        <td><RouterLink :to="{ name: 'invoice-edit', params: { id: invoice.id } }">Edit</RouterLink></td>
      </tr>
    </table>
  </main>
</template>
