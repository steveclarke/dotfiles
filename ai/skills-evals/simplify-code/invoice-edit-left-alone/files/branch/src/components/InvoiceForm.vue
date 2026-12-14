<script setup>
import { reactive } from "vue"

const props = defineProps({
  invoice: { type: Object, required: true },
  saving: { type: Boolean, default: false },
})

const emit = defineEmits(["save", "cancel"])

// The user edits a draft; the invoice itself changes only when the save succeeds.
const draft = reactive({ memo: props.invoice.memo, dueOn: props.invoice.dueOn })
</script>

<template>
  <form class="invoice-form" @submit.prevent="emit('save', { ...draft })">
    <label>
      Memo
      <textarea v-model="draft.memo" rows="3" />
    </label>
    <label>
      Due on
      <input v-model="draft.dueOn" type="date" required />
    </label>
    <footer class="invoice-form__actions">
      <button type="button" @click="emit('cancel')">Cancel</button>
      <button type="submit" :disabled="saving">Save</button>
    </footer>
  </form>
</template>

<style scoped>
.invoice-form__actions {
  position: sticky;
  bottom: 0;
  display: flex;
  justify-content: flex-end;
  gap: 0.5rem;
}
</style>
