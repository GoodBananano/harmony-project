/**
 * 设备测试示例
 * 负责演示真机或模拟器环境下的基础 Ability 测试。
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { describe, beforeAll, beforeEach, afterEach, afterAll, it, expect } from '@ohos/hypium';

// 真机/模拟器上的 Ability 测试示例。
/**
 * 这里保留基础断言，主要用于确认测试环境可以正常运行。
 */
export default function abilityTest() {
  describe('ActsAbilityTest', () => {
    // 当前测试套件开始前只执行一次。
    beforeAll(() => {
      // 可以在这里做统一准备。
    })
    // 每个测试用例执行前都会触发。
    beforeEach(() => {
      // 可以在这里重置测试数据。
    })
    // 每个测试用例执行后都会触发。
    afterEach(() => {
      // 可以在这里清理测试数据。
    })
    // 当前测试套件结束后只执行一次。
    afterAll(() => {
      // 可以在这里释放资源。
    })
    // 一个最简单的断言测试用例。
    it('assertContain', 0, () => {
      hilog.info(0x0000, 'testTag', '%{public}s', 'it begin');
      let a = 'abc';
      let b = 'b';
      // 判断字符串 a 是否包含 b，并判断 a 是否等于自己。
      expect(a).assertContain(b);
      expect(a).assertEqual(a);
    })
  })
}
