/**
 * 设备测试入口
 * 负责把多个 ohosTest 测试文件统一注册。
 */
import experiment4Test from './experiment4.test'
import abilityTest from './Ability.test';

/**

 * 真机/模拟器测试入口：把多个测试文件统一注册进来。

 */
export default function testsuite() {
  // Ability 基础测试。
  abilityTest();
  // experiment4 示例测试。
  experiment4Test()
}
