<template>
  <div class="flex h-[50vh] flex-col items-center justify-center space-y-3 rounded-2xl bg-white p-10 text-center shadow-sm ring-1 ring-slate-100">
    <p class="text-sm font-semibold uppercase tracking-widest text-slate-400">404</p>
    <h3 class="text-2xl font-bold text-slate-900">页面不存在</h3>
    <p class="text-sm text-slate-600">找不到请求的页面，返回首页继续浏览吧。</p>
    <router-link
      to="/"
      class="rounded-lg bg-slate-900 px-4 py-2 text-sm font-medium text-white shadow-sm transition hover:bg-slate-800"
    >
      返回首页
    </router-link>
  </div>
</template>

