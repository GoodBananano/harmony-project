/**
 * 设备测试补充示例
 * 负责演示 assertEqual 相等断言的基础写法。
 */
import { describe, beforeAll, beforeEach, afterEach, afterAll, it, expect } from '@ohos/hypium'

/**

 * 另一个测试示例，用来演示 assertEqual 的写法。

 */
export default function experiment4Test() {
  describe('experiment4Test', () => {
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
    // 一个最简单的相等断言测试。
    it('assertEqual', 0, () => {
      let a = 'test'
      // 判断变量 a 是否等于预期字符串。
      expect(a).assertEqual('test')
    })
  })
}
