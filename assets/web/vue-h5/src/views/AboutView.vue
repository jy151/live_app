<template>
  <section class="space-y-6">
    <div class="rounded-2xl bg-white p-8 shadow-sm ring-1 ring-slate-100">
      <h2 class="text-2xl font-bold text-slate-900">关于本示例</h2>
      <p class="mt-3 max-w-3xl text-base text-slate-600">
        这是一个基于 Vite + Vue 3 的起始项目，已封装基础路由并集成 Tailwind CSS，方便快速开发
        H5 页面。你可以在路由表中添加更多页面或守卫逻辑，也可以在组件中直接使用 Tailwind 原子类。
      </p>
    </div>

    <div class="grid gap-4 md:grid-cols-3">
      <div class="rounded-xl bg-white p-5 shadow-sm ring-1 ring-slate-100">
        <p class="text-sm font-medium text-slate-500">统一入口</p>
        <p class="mt-2 text-sm text-slate-700">
          路由创建与挂载封装在 <code>setupRouter</code> 内，主入口只需要调用一次。
        </p>
      </div>
      <div class="rounded-xl bg-white p-5 shadow-sm ring-1 ring-slate-100">
        <p class="text-sm font-medium text-slate-500">可扩展</p>
        <p class="mt-2 text-sm text-slate-700">
          可按需在路由表中增加模块化分组，或添加导航守卫处理鉴权、埋点等逻辑。
        </p>
      </div>
      <div class="rounded-xl bg-white p-5 shadow-sm ring-1 ring-slate-100">
        <p class="text-sm font-medium text-slate-500">设计友好</p>
        <p class="mt-2 text-sm text-slate-700">
          Tailwind 提供丰富的设计令牌，能快速实现响应式与主题定制，减少样式维护成本。
        </p>
      </div>
    </div>
  </section>
</template>

