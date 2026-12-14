<script setup>
defineProps({ message: { type: String, required: true } })
const emit = defineEmits(["confirm", "cancel"])
</script>

<template>
  <dialog open class="rounded-lg p-4 shadow-lg">
    <p>{{ message }}</p>
    <div class="mt-4 flex justify-end gap-2">
      <button type="button" @click="emit('cancel')">Cancel</button>
      <button type="button" class="text-red-600" @click="emit('confirm')">Delete</button>
    </div>
  </dialog>
</template>
