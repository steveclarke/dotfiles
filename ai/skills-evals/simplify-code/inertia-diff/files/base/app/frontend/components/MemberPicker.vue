<script setup>
import { computed, ref } from "vue"
import debounce from "lodash-es/debounce"

const props = defineProps({ members: { type: Array, required: true } })
const emit = defineEmits(["pick"])

const typed = ref("")
const needle = ref("")
const update = debounce((value) => (needle.value = value.toLowerCase()), 200)

const matches = computed(() => props.members.filter((member) => member.name.toLowerCase().includes(needle.value)))
</script>

<template>
  <div>
    <input v-model="typed" type="text" placeholder="Find a member" class="rounded border px-3 py-2" @input="update(typed)" />
    <button v-for="member in matches" :key="member.id" type="button" class="block" @click="emit('pick', member)">
      {{ member.name }}
    </button>
  </div>
</template>
