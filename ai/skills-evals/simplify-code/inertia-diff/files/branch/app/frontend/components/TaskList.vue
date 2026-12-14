<script setup>
import { onMounted, ref } from "vue"
import TaskRow from "./TaskRow.vue"

const props = defineProps({
  projectId: { type: Number, required: true },
})

const tasks = ref([])
const loading = ref(true)

onMounted(async () => {
  const response = await fetch(`/projects/${props.projectId}/tasks.json`)
  tasks.value = await response.json()
  loading.value = false
})
</script>

<template>
  <p v-if="loading" class="mt-4 text-sm text-gray-500">Loading tasks…</p>
  <ul v-else class="mt-4 divide-y">
    <TaskRow v-for="task in tasks" :key="task.id" :task="task" />
  </ul>
</template>
