/**
 * 本地单元测试入口
 * 负责把本地测试用例注册到测试套件中。
 */
import localUnitTest from './LocalUnit.test';

/**

 * 本地单元测试入口：DevEco 运行测试时会先调用这个函数。

 */
export default function testsuite() {
  // 把具体测试用例注册进测试套件。
  localUnitTest();
}
