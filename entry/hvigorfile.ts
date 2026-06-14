import { hapTasks } from '@ohos/hvigor-ohos-plugin';

// entry 模块的 Hvigor 构建配置文件。
// hapTasks 用来把 entry 模块打包成 HarmonyOS 的 HAP 安装包。
export default {
  system: hapTasks, /* 系统内置构建任务，不建议修改。 */
  plugins: []       /* 自定义构建插件列表，当前模块没有额外插件。 */
}
