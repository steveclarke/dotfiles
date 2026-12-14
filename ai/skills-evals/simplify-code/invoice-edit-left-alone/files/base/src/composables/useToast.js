import { reactive } from "vue"

const toasts = reactive([])

export function useToast() {
  function push(kind, message) {
    const toast = { id: crypto.randomUUID(), kind, message }
    toasts.push(toast)
    setTimeout(() => toasts.splice(toasts.indexOf(toast), 1), 4000)
  }

  return {
    toasts,
    success: (message) => push("success", message),
    error: (message) => push("error", message),
  }
}
