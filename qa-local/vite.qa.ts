import { mergeConfig } from 'vite'
import projectConfig from '../vite.config'

export default mergeConfig(projectConfig, {
  server: { watch: { ignored: ['**/qa-local/runtime/**', '**/target/**'] } },
})
