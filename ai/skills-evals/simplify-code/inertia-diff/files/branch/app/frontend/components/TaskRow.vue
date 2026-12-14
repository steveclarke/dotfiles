<script setup>
import { ref, watch } from "vue"
import { router } from "@inertiajs/vue3"
import { useToast } from "@/composables/useToast"
import TaskMenu from "./TaskMenu.vue"

const props = defineProps({
  task: { type: Object, required: true },
})

const toast = useToast()

const done = ref(props.task.done)
watch(
  () => props.task.done,
  (value) => {
    done.value = value
  },
)

const hovered = ref(false)
const menuOpen = ref(false)

async function toggleDone() {
  const csrfToken = document.querySelector('meta[name="csrf-token"]').content

  await fetch(`/tasks/${props.task.id}`, {
    method: "PATCH",
    headers: { "Content-Type": "application/json", "X-CSRF-Token": csrfToken },
    body: JSON.stringify({ task: { done: !done.value } }),
  })

  router.reload()
  toast.success(done.value ? "Task reopened" : "Task marked as done")
}
</script>

<template>
  <li
    class="relative flex items-center gap-3 py-2"
    @mouseenter="hovered = true"
    @mouseleave="hovered = false"
  >
    <input type="checkbox" :checked="done" @change="toggleDone" />
    <span :class="{ 'text-gray-400 line-through': done }">{{ task.title }}</span>
    <button
      v-if="hovered"
      type="button"
      class="ml-auto text-sm text-gray-500"
      @click="menuOpen = !menuOpen"
    >
      More
    </button>
    <TaskMenu v-show="menuOpen" :task="task" @close="menuOpen = false" />
  </li>
</template>
