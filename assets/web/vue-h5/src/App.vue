<script setup lang="ts">
import { RouterLink, RouterView, useRoute } from 'vue-router'

const route = useRoute()

const navItems = [
  { to: '/', label: '首页' },
  { to: '/about', label: '关于' },
]
</script>

<template>
    <main >
      <RouterView />
    </main>
</template>
