<script setup>
import ProjectSearch from "@/components/ProjectSearch.vue"

defineProps({ projects: { type: Array, required: true } })
</script>

<template>
  <main class="mx-auto max-w-2xl p-6">
    <h1 class="text-2xl font-semibold">Projects</h1>
    <ProjectSearch class="mt-4" />
    <ul class="mt-4 divide-y">
      <li v-for="project in projects" :key="project.id" class="py-2">
        <a :href="`/projects/${project.id}`">{{ project.name }}</a>
      </li>
    </ul>
  </main>
</template>
