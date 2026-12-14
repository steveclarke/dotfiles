<script setup>
import TaskFilter from "@/components/TaskFilter.vue"
import MemberPicker from "@/components/MemberPicker.vue"

defineProps({
  project: { type: Object, required: true },
  tasks: { type: Array, required: true },
  members: { type: Array, required: true },
  filter: { type: String, default: "" },
})
</script>

<template>
  <main class="mx-auto max-w-2xl p-6">
    <h1 class="text-2xl font-semibold">{{ project.name }}</h1>
    <TaskFilter :initial="filter" class="mt-4" />
    <ul class="mt-4 divide-y">
      <li v-for="task in tasks" :key="task.id" class="py-2">{{ task.title }}</li>
    </ul>
    <MemberPicker :members="members" class="mt-6" />
  </main>
</template>
