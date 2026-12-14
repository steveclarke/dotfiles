<script setup>
import { ref } from "vue"
import { router } from "@inertiajs/vue3"
import { useDebounce } from "@/composables/useDebounce"

const props = defineProps({ initial: { type: String, default: "" } })
const text = ref(props.initial)

const apply = useDebounce((value) => {
  router.get(window.location.pathname, { filter: value }, { preserveState: true, replace: true })
}, 300)
</script>

<template>
  <input v-model="text" type="search" placeholder="Filter tasks" class="rounded border px-3 py-2" @input="apply(text)" />
</template>
