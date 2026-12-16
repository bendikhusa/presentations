import { defineShikiSetup } from '@slidev/types'
import systemrdl from './systemrdl.tmLanguage.json'

export default defineShikiSetup(() => ({
  langs: [systemrdl],
}))
