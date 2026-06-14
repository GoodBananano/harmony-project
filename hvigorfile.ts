import { appTasks } from '@ohos/hvigor-ohos-plugin';

// 项目级 Hvigor 构建配置文件。
// appTasks 是鸿蒙应用工程默认的构建任务，一般保持默认即可。
export default {
  system: appTasks, /* 系统内置构建任务，不建议修改。 */
  plugins: []       /* 自定义构建插件列表，当前项目没有额外插件。 */
}
