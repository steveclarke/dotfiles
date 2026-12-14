<script setup>
defineProps({ count: { type: Number, required: true } })
</script>

<template>
  <span class="rounded-full bg-gray-100 px-2 text-xs text-gray-600">{{ count }} open</span>
</template>
