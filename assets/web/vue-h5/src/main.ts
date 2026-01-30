import { createApp } from 'vue'
import App from './App.vue'
import { setupRouter } from './router'
import './style.css'
import { exposeSupportToWindow } from './bridge/exposeSupport'
import { setupVant } from './plugins/vant'
import { Toast } from 'vant';

const app = createApp(App)
app.use(Toast);

setupRouter(app)
setupVant(app)

exposeSupportToWindow()

app.mount('#app')
