import { createRouter, createWebHistory } from "vue-router"

export const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: "/", redirect: { name: "invoices" } },
    { path: "/invoices", name: "invoices", component: () => import("./pages/InvoicesPage.vue") },
  ],
})
