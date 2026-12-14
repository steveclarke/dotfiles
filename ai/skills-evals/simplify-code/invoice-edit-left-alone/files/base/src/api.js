// JSON requests to the billing API. Throws with the server's message on a failed response.
export async function apiFetch(path, { method = "GET", body, signal } = {}) {
  const response = await fetch(`/api${path}`, {
    method,
    body,
    signal,
    headers: { Accept: "application/json", "Content-Type": "application/json" },
  })
  const data = response.status === 204 ? null : await response.json()
  if (!response.ok) throw new Error(data?.error ?? `Request failed (${response.status})`)
  return data
}
