<script setup>
import { ref, watch } from "vue"
import { useDebounceFn } from "@vueuse/core"

const query = ref("")
const results = ref([])
let controller = null

// Searches as the user types; aborts the previous request so a slow reply cannot overwrite a newer one.
const search = useDebounceFn(async (value) => {
  controller?.abort()
  controller = new AbortController()
  if (!value) return (results.value = [])
  try {
    const response = await fetch(`/search.json?q=${encodeURIComponent(value)}`, { signal: controller.signal })
    results.value = await response.json()
  } catch (error) {
    if (error.name !== "AbortError") throw error
  }
}, 250)

watch(query, search)
</script>

<template>
  <div class="relative">
    <input v-model="query" type="search" placeholder="Search projects" class="w-full rounded border px-3 py-2" />
    <ul v-if="results.length" class="absolute mt-1 w-full rounded bg-white shadow">
      <li v-for="result in results" :key="result.id"><a :href="result.url" class="block px-3 py-2">{{ result.name }}</a></li>
    </ul>
  </div>
</template>
