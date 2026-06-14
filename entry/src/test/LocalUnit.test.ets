/**
 * 本地单元测试示例
 * 负责演示 Hypium 的 describe、it 和 expect 断言写法。
 */
import { describe, beforeAll, beforeEach, afterEach, afterAll, it, expect } from '@ohos/hypium';

/**
 * 本地单元测试示例，主要演示 Hypium 测试框架的基本写法。
 */
export default function localUnitTest() {
  describe('localUnitTest', () => {
    // beforeAll：当前测试套件开始前只执行一次。
    beforeAll(() => {
      // 这里可以放测试前的统一准备代码。
    });
    // beforeEach：每个 it 测试用例开始前都会执行。
    beforeEach(() => {
      // 这里可以重置变量，避免上一个测试影响下一个测试。
    });
    // afterEach：每个 it 测试用例结束后都会执行。
    afterEach(() => {
      // 这里可以清理临时数据。
    });
    // afterAll：当前测试套件全部结束后只执行一次。
    afterAll(() => {
      // 这里可以释放测试资源。
    });
    // it 表示一个具体测试用例。
    it('assertContain', 0, () => {
      let a = 'abc';
      let b = 'b';
      // expect 是断言：判断实际结果是否符合预期。
      expect(a).assertContain(b);
      expect(a).assertEqual(a);
    });
  });
}
