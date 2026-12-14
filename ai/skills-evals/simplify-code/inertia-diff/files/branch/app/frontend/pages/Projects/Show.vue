<script setup>
import TaskFilter from "@/components/TaskFilter.vue"
import MemberPicker from "@/components/MemberPicker.vue"
import TaskList from "@/components/TaskList.vue"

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
    <TaskList :project-id="project.id" />
    <MemberPicker :members="members" class="mt-6" />
  </main>
</template>
