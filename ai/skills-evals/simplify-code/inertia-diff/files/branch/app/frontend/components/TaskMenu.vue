<script setup>
import { ref } from "vue"
import { router } from "@inertiajs/vue3"
import { DatePicker } from "v-calendar"
import ConfirmDialog from "./ConfirmDialog.vue"

const props = defineProps({
  task: { type: Object, required: true },
})

const emit = defineEmits(["close"])

const confirmingDelete = ref(false)

function setDueDate(date) {
  router.patch(
    `/tasks/${props.task.id}`,
    { task: { due_on: date } },
    { preserveScroll: true, onSuccess: () => emit("close") },
  )
}

function destroy() {
  router.delete(`/tasks/${props.task.id}`, { preserveScroll: true })
}
</script>

<template>
  <div class="absolute right-0 top-full z-10 w-72 rounded-lg bg-white p-3 shadow-lg">
    <p class="text-xs font-medium uppercase text-gray-500">Due date</p>
    <DatePicker :model-value="task.due_on" @update:model-value="setDueDate" />
    <button type="button" class="mt-3 text-sm text-red-600" @click="confirmingDelete = true">
      Delete task
    </button>
    <ConfirmDialog
      v-if="confirmingDelete"
      :message="`Delete “${task.title}”?`"
      @confirm="destroy"
      @cancel="confirmingDelete = false"
    />
  </div>
</template>
