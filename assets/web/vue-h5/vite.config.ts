import { defineConfig, loadEnv } from 'vite'
import vue from '@vitejs/plugin-vue'

// https://vite.dev/config/
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const base = env.VITE_BASE?.trim() || '/'

  return {
    base,
    plugins: [vue()],
    server: {
      host: '0.0.0.0', // 监听所有网络接口，支持 127.0.0.1 和 localhost 访问
      port: 5173, // 默认端口，可根据需要修改
      allowedHosts: [
        '.cpolar.cn',
        '.cpolar.top'
      ]
    },
  }
})
