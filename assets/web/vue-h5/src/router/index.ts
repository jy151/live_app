import type { App } from 'vue'
import {
  createRouter,
  createWebHashHistory,
  createWebHistory,
  type RouteRecordRaw,
} from 'vue-router'

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    name: 'home',
    component: () => import('../views/HomeView.vue'),
    meta: { title: '首页' },
  },
  {
    path: '/preview',
    name: 'preview',
    component: () => import('../views/preview.vue'),
    meta: { title: '预览' },
  },
  {
    path: '/push',
    name: 'push',
    component: () => import('../views/push.vue'),
    meta: { title: '预览' },
  },

  {
    path: '/:pathMatch(.*)*',
    name: 'not-found',
    component: () => import('../views/NotFoundView.vue'),
    meta: { title: '页面未找到' },
  },
]

const router = createRouter({ 
  history: (() => {
    // 默认优先 hash（尤其是线上以 /live/#/xxx 形式访问时），避免环境变量未配置导致始终落到主页
    const mode =
      import.meta.env.VITE_ROUTER_MODE ||
      (typeof window !== 'undefined' && window.location.hash.startsWith('#/')
        ? 'hash'
        : 'history')

    return mode === 'hash'
      ? createWebHashHistory(import.meta.env.BASE_URL)
      : createWebHistory(import.meta.env.BASE_URL)
  })(),
  routes,
  scrollBehavior: () => ({ top: 0 }),
})

router.afterEach((to) => {
  if (to.meta?.title) {
    document.title = String(to.meta.title)
  }
})

export function setupRouter(app: App) {
  app.use(router)
}

export default router

