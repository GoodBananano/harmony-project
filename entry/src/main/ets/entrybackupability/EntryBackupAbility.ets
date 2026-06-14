/**
 * 备份恢复 Ability
 * 负责系统备份和恢复时的扩展入口。
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BackupExtensionAbility, BundleVersion } from '@kit.CoreFileKit';

const DOMAIN = 0x0000;
/**
 * 备份恢复扩展 Ability：系统做应用数据备份或恢复时会调用这里。
 * 当前课程项目没有复杂云备份逻辑，所以这里只保留日志和异步占位。
 */
export default class EntryBackupAbility extends BackupExtensionAbility {
  /**
   * 备份时触发。
   */
  async onBackup() {
    hilog.info(DOMAIN, 'testTag', 'onBackup ok');
    await Promise.resolve();
  }

  /**
   * 恢复备份时触发，bundleVersion 表示恢复的数据版本。
   */
  async onRestore(bundleVersion: BundleVersion) {
    hilog.info(DOMAIN, 'testTag', 'onRestore ok %{public}s', JSON.stringify(bundleVersion));
    await Promise.resolve();
  }
}
