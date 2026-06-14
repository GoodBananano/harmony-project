/**
 * 登录注册页面
 * 负责前端模拟登录、注册、登录状态保存和返回首页。
 */
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

/**
 * 登录注册页面：只做前端模拟登录，不连接真实的后端。
 * 登录成功后用 AppStorage 保存登录状态，其他页面可以读取当前账号。
 */
@Entry
@Component
struct LoginRegisterPage {
  /**
   * 登录/注册模式切换，以及输入框内容。
   */
  @State isRegisterMode: boolean = false;
  @State account: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';

  /**
   * 模拟注册账号：当前页面有效，重启应用后不会保留。
   */
  @State registeredAccount: string = '';
  @State registeredPassword: string = '';

  /**
   * 内置测试账号，方便老师或自己直接登录。
   */
  private demoAccount: string = 'banana';
  private demoPassword: string = '123456';

  /**
   * 页面颜色配置，统一黑白主题。
   */
  private primary: string = '#111111';
  private bg: string = '#F5F5F5';
  private surface: string = '#FFFFFF';
  private textMain: string = '#111111';
  private textSub: string = '#777777';
  private divider: string = '#E6E6E6';
  private danger: string = '#C73535';

  /**
   * 页面出现时，如果已经登录，就直接进入首页。
   */
  aboutToAppear() {
    const isLoggedIn = (AppStorage.Get('isLoggedIn') as boolean) || false;
    if (isLoggedIn) {
      router.replaceUrl({ url: 'pages/home_page' });
    }
  }

  /**
   * 切换登录/注册模式，并清空密码输入。
   */
  switchMode(registerMode: boolean) {
    this.isRegisterMode = registerMode;
    this.password = '';
    this.confirmPassword = '';
  }

  /**
   * 登录校验：支持内置账号和当前页面临时注册账号。
   */
  login() {
    if (this.account.trim().length === 0 || this.password.trim().length === 0) {
      promptAction.showToast({ message: '请输入账号和密码' });
      return;
    }
    const isDemoUser = this.account === this.demoAccount && this.password === this.demoPassword;
    const isRegisteredUser = this.account === this.registeredAccount && this.password === this.registeredPassword;
    if (!isDemoUser && !isRegisteredUser) {
      promptAction.showToast({ message: '账号或密码不正确' });
      return;
    }
    AppStorage.SetOrCreate('isLoggedIn', true);
    AppStorage.SetOrCreate('loginAccount', this.account.trim());
    promptAction.showToast({ message: '登录成功' });
    router.replaceUrl({ url: 'pages/home_page' });
  }

  /**
   * 前端模拟注册：只校验账号、密码和确认密码，不写后端。
   */
  register() {
    if (this.account.trim().length === 0 || this.password.trim().length === 0) {
      promptAction.showToast({ message: '请输入账号和密码' });
      return;
    }
    if (this.password.length < 6) {
      promptAction.showToast({ message: '密码至少需要6位' });
      return;
    }
    if (this.password !== this.confirmPassword) {
      promptAction.showToast({ message: '两次输入的密码不一致' });
      return;
    }
    this.registeredAccount = this.account.trim();
    this.registeredPassword = this.password;
    this.isRegisterMode = false;
    this.confirmPassword = '';
    promptAction.showToast({ message: '注册成功，请登录' });
  }

  /**
   * 页面主体：背景、头部、表单卡片和返回按钮。
   */
  build() {
    Stack() {
      Column() {
        Column()
          .width('100%')
          .height(228)
          .backgroundColor(this.primary)
          .borderRadius({ bottomLeft: 40, bottomRight: 40 })

        Column()
          .width('100%')
          .layoutWeight(1)
          .backgroundColor(this.bg)
      }
      .width('100%').height('100%')

      Column() {
        this.buildHeader()
        this.buildFormCard()
      }
      .width('100%')
      .height('100%')
      .padding({ left: 24, right: 24, top: 92, bottom: 28 })

      Column() {
        Image($r('app.media.ic_back')).width(20).height(20)
      }
      .width(40).height(40)
      .borderRadius(20)
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 8, color: 'rgba(0,0,0,0.16)', offsetY: 2 })
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .position({ x: 20, y: 34 })
      .onClick(() => {
        router.back();
      })
    }
    .width('100%').height('100%').backgroundColor(this.bg)
  }

  /**
   * 顶部标题区域。
   */
  @Builder
  buildHeader() {
    Column() {
      Column() {
        Image($r('app.media.ic_user')).width(32).height(32)
      }
      .width(58).height(58).borderRadius(29).backgroundColor('#FFFFFF')
      .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
      .margin({ bottom: 16 })

      Text('旅行攻略管理')
        .fontSize(28).fontWeight(900).fontColor('#FFFFFF')
        .maxLines(1)
      Text(this.isRegisterMode ? '创建一个本地测试账号' : '登录后继续整理你的旅行计划')
        .fontSize(14).fontColor('rgba(255,255,255,0.76)')
        .margin({ top: 8 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: 28 })
  }

  /**
   * 登录/注册表单卡片。
   */
  @Builder
  buildFormCard() {
    Column() {
      Row() {
        this.modeTab('登录', false)
        this.modeTab('注册', true)
      }
      .width('100%')
      .height(46)
      .padding(4)
      .backgroundColor(this.bg)
      .borderRadius(23)
      .margin({ bottom: 26 })

      this.inputField('账号', '请输入账号', this.account, 'account', false)
      this.inputField('密码', '请输入密码', this.password, 'password', true)
      if (this.isRegisterMode) {
        this.inputField('确认密码', '请再次输入密码', this.confirmPassword, 'confirm', true)
      }

      Button(this.isRegisterMode ? '注册' : '登录')
        .width('100%')
        .height(50)
        .backgroundColor(this.primary)
        .borderRadius(25)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .margin({ top: 8 })
        .onClick(() => {
          if (this.isRegisterMode) {
            this.register();
          } else {
            this.login();
          }
        })

    }
    .width('100%')
    .padding({ left: 22, right: 22, top: 24, bottom: 24 })
    .backgroundColor(this.surface)
    .borderRadius(24)
    .shadow({ radius: 18, color: 'rgba(0,0,0,0.14)', offsetY: 8 })
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 登录和注册两个切换按钮。
   */
  @Builder
  modeTab(label: string, registerMode: boolean) {
    Text(label)
      .layoutWeight(1)
      .height('100%')
      .fontSize(15)
      .fontWeight(this.isRegisterMode === registerMode ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(this.isRegisterMode === registerMode ? '#FFFFFF' : this.textSub)
      .textAlign(TextAlign.Center)
      .backgroundColor(this.isRegisterMode === registerMode ? this.primary : 'rgba(0,0,0,0)')
      .borderRadius(20)
      .onClick(() => {
        this.switchMode(registerMode);
      })
  }

  /**
   * 通用输入框，账号、密码、确认密码都用这个 Builder。
   */
  @Builder
  inputField(label: string, placeholder: string, value: string, field: string, isPassword: boolean) {
    Column() {
      Text(label)
        .width('100%')
        .fontSize(13)
        .fontColor(this.textSub)
        .margin({ bottom: 8 })
      TextInput({ placeholder: placeholder, text: value })
        .width('100%')
        .height(48)
        .backgroundColor(this.bg)
        .borderRadius(14)
        .border({ width: 0.6, color: this.divider })
        .padding({ left: 14, right: 14 })
        .fontSize(15)
        .type(isPassword ? InputType.Password : InputType.Normal)
        .onChange((text: string) => {
          if (field === 'account') {
            this.account = text;
          } else if (field === 'password') {
            this.password = text;
          } else {
            this.confirmPassword = text;
          }
        })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: 16 })
  }
}
