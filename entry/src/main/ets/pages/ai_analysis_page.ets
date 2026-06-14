/**
 * AI 智能解析页面
 * 负责链接输入、平台切换和简单动画展示。
 */
import router from '@ohos.router';

/**
 * AI 智能解析页面：目前是前端展示和链接输入，不连接跳转读取抖音和小红书的内容。
 * 主要演示 ArkUI 的动画、输入框、弹出菜单和页面跳转。
 */
@Entry
@Component
struct AiAnalysisPage {
  /**
   * 输入框中的链接，以及顶部 AI 圆形图标的浮动动画状态。
   */
  @State inputLink: string = '';
  @State floatingUp: boolean = false;

  /**
   * 当前选择的平台：0 小红书，1 抖音。
   */
  @State currentPlatform: number = 0;
  @State showPlatformMenu: boolean = false;
  @State contentOffsetY: number = 0;

  /**
   * 平台名称和对应输入框提示文字。
   */
  private platforms: string[] = ['小红书', '抖音'];
  private platformPlaceholders: string[] = ['粘贴小红书链接', '粘贴抖音链接'];

  /**
   * 页面颜色配置。
   */
  private primary: string = '#111111';
  private bg: string = '#F6F6F6';
  private surface: string = '#FFFFFF';
  private textMain: string = '#102033';
  private textBody: string = '#334155';
  private textMuted: string = '#5B6B7C';
  private divider: string = '#E6E6E6';

  private floatTimer: number = -1;

  /**
   * 页面出现时启动一个定时器，让 AI 圆形图标上下浮动。
   */
  aboutToAppear() {
    if (this.floatTimer === -1) {
      this.floatTimer = setInterval(() => {
        this.floatingUp = !this.floatingUp;
      }, 2000);
    }
  }

  /**
   * 页面离开时清除定时器，避免后台继续运行。
   */
  aboutToDisappear() {
    if (this.floatTimer !== -1) {
      clearInterval(this.floatTimer);
      this.floatTimer = -1;
    }
  }

  /**
   * 控制平台选择菜单显示/隐藏，并让内容整体上移一点。
   */
  setPlatformMenuVisible(visible: boolean) {
    animateTo({ duration: 260, curve: Curve.EaseInOut }, () => {
      this.showPlatformMenu = visible;
      this.contentOffsetY = visible ? -100 : 0;
    });
  }

  /**
   * 页面主体：返回按钮、AI 动画区域、链接输入框和平台菜单。
   */
  build() {
    Column() {
      Row() {
        Image($r('app.media.ic_back'))
          .width(22)
          .height(22)
          .margin({ left: 11, right: 11, top: 11, bottom: 11 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/home_page' });
          })
        Blank()
      }
      .width('100%')
      .height(56)
      .padding({ left: 4, right: 16 })

      Column() {
        Stack() {
          Column()
            .width(140)
            .height(180)
            .backgroundColor('#EFEFEF')
            .borderRadius(20)
            .alignSelf(ItemAlign.Start)
            .margin({ left: -20, top: -10 })

          Column()
            .width(140)
            .height(180)
            .backgroundColor('#E6E6E6')
            .borderRadius(20)
            .alignSelf(ItemAlign.End)
            .margin({ right: -20, top: 30 })

          Column() {
            Text('AI')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
          }
          .width(88)
          .height(88)
          .linearGradient({
            direction: GradientDirection.RightBottom,
            colors: [['#111111', 0.0], ['#777777', 1.0]]
          })
          .borderRadius(44)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .position({ x: 96, y: 70 })
          .zIndex(5)
          .shadow({
            radius: 24,
            color: 'rgba(0,0,0,0.26)',
            offsetX: 0,
            offsetY: 8
          })
          .translate({ y: this.floatingUp ? -12 : 0 })
          .animation({ duration: 2000, curve: Curve.EaseInOut })

          Row() {
            Column().width(3).height(60)
              .linearGradient({ colors: [['rgba(0,0,0,0.35)', 0.0], ['rgba(0,0,0,0)', 1.0]] })
              .borderRadius(1.5).margin({ right: 24 })
            Column().width(60).height(3)
              .linearGradient({ direction: GradientDirection.Right, colors: [['rgba(0,0,0,0)', 0.0], ['rgba(0,0,0,0.35)', 1.0]] })
              .borderRadius(1.5).margin({ bottom: 24 })
            Column().width(3).height(60)
              .linearGradient({ colors: [['rgba(0,0,0,0)', 0.0], ['rgba(0,0,0,0.35)', 1.0]] })
              .borderRadius(1.5).margin({ left: 24 })
          }
          .position({ x: 120, y: 50 })
          .zIndex(3)
        }
        .width(280)
        .height(250)

        Text('智能解析')
          .fontSize(36)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.textMain)
          .margin({ top: 30, bottom: 12 })

        Row() {
          Image($r('app.media.ic_help')).width(18).height(18).margin({ right: 8 })
          Text('复制笔记链接，自动解析旅行地点')
            .fontSize(14)
            .fontColor(this.textMuted)
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .margin({ bottom: 40 })

        Stack() {
          Row() {
            Row() {
              Image(this.currentPlatform === 0 ? $r('app.media.ic_book') : $r('app.media.ic_music'))
                .width(18)
                .height(18)
                .margin({ right: 6 })
              Image($r('app.media.ic_chevron_down_disabled')).width(14).height(14)
            }
            .padding({ left: 14, right: 10 })
            .border({ width: { right: 1 }, color: this.divider })
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.setPlatformMenuVisible(!this.showPlatformMenu);
            })

            TextInput({ placeholder: this.platformPlaceholders[this.currentPlatform], text: this.inputLink })
              .layoutWeight(1)
              .fontSize(14)
              .fontColor(this.textMain)
              .placeholderColor(this.textMuted)
              .backgroundColor('transparent')
              .padding({ left: 12 })
              .height('100%')
              .onChange((value: string) => { this.inputLink = value; })

            Row() {
              Image($r('app.media.ic_send_white')).width(20).height(20)
            }
            .width(38)
            .height(38)
            .backgroundColor(this.primary)
            .borderRadius(19)
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            .margin({ left: 8 })
            .shadow({ radius: 10, color: 'rgba(0,0,0,0.24)', offsetX: 0, offsetY: 2 })
          }
          .width('88%')
          .height(52)
          .backgroundColor(this.surface)
          .borderRadius(26)
          .padding({ left: 4, right: 4 })
          .alignItems(VerticalAlign.Center)
          .border({ width: 1, color: this.divider })
          .shadow({ radius: 16, color: 'rgba(0,0,0,0.14)', offsetY: 6 })

          if (this.showPlatformMenu) {
            Column() {
              ForEach(this.platforms, (platform: string, index: number) => {
                Row() {
                  Image(index === 0 ? $r('app.media.ic_book') : $r('app.media.ic_music'))
                    .width(18).height(18).margin({ right: 8 })
                  Text(platform).fontSize(14).fontColor(this.textMain)
                }
                .width('100%')
                .padding({ left: 16, right: 16, top: 12, bottom: 12 })
                .backgroundColor(index === this.currentPlatform ? '#EFEFEF' : 'transparent')
                .onClick(() => {
                  this.currentPlatform = index;
                  this.setPlatformMenuVisible(false);
                })
              })
            }
            .width(120)
            .backgroundColor(this.surface)
            .borderRadius(16)
            .border({ width: 1, color: this.divider })
            .shadow({ radius: 12, color: 'rgba(0,0,0,0.18)', offsetX: 0, offsetY: 4 })
            .position({ x: '6%', y: 60 })
            .zIndex(10)
            .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: -10 })))
          }
        }
        .width('100%')

        Text('支持小红书、抖音等平台链接')
          .fontSize(12)
          .fontColor(this.textMuted)
          .margin({ top: 16 })
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .translate({ y: this.contentOffsetY })
      .animation({ duration: 300, curve: Curve.EaseInOut })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.bg)
  }
}
