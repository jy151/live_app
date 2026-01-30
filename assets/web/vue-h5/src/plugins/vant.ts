import type { App } from 'vue'
import { Button, Cell, CellGroup, Field, Form, NavBar } from 'vant'
import 'vant/lib/index.css'

export function setupVant(app: App) {
  app.use(Button)
  app.use(Cell)
  app.use(CellGroup)
  app.use(Field)
  app.use(Form)
  app.use(NavBar)
}

