/**
 * 关注/粉丝列表页面 · 高级黑白主题
 */
import router from '@ohos.router';

@Entry
@Component
struct SocialFollowPage {
  /**
   * 当前 Tab：0 表示关注，1 表示粉丝。
   */
  @State currentTab: number = 0;

  /**
   * 页面颜色配置。
   */
  private primary: string = '#111111';
  private textMuted: string = '#5B6B7C';
  private surface: string = '#FFFFFF';
  private bg: string = '#F6F6F6';
  private divider: string = '#E6E6E6';

  /**
   * 从个人页跳转过来时，可以通过 defaultTab 指定默认打开关注或粉丝。
   */
  aboutToAppear() {
    const params = router.getParams() as Record<string, number>;
    if (params && params.defaultTab !== undefined) {
      this.currentTab = params.defaultTab;
    }
  }

  /**
   * 页面主体：顶部 Tab + 空状态。
   */
  build() {
    Column() {
      this.buildTopBar()

      Scroll() {
        Column() {
          Column() {
            Stack() {
              Circle().width(100).height(100).fill('#EFEFEF')
              Image($r('app.media.ic_user')).width(46).height(46)
            }.margin({ bottom: 20 })

            Text(this.currentTab === 0 ? '还没有关注的人哦~' : '还没有粉丝哦~')
              .fontSize(15).fontColor(this.textMuted).fontWeight(500)
          }
          .width('100%').padding({ top: 120 })
          .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
        }.width('100%')
      }
      .layoutWeight(1).backgroundColor(this.bg)
    }
    .width('100%').height('100%').backgroundColor(this.bg)
  }

  /**
   * 顶部栏：返回按钮和关注/粉丝切换。
   */
  @Builder
  buildTopBar() {
    Column() {
      Row() {
        Image($r('app.media.ic_back')).width(22).height(22)
          .margin({ left: 9, right: 9, top: 9, bottom: 9 })
          .onClick(() => { router.back(); })

        Blank()

        Row() {
          Column() {
            Text('关注').fontSize(14)
              .fontWeight(this.currentTab === 0 ? 600 : 400)
              .fontColor(this.currentTab === 0 ? '#FFFFFF' : this.textMuted)
              .padding({ left: 28, right: 28, top: 10, bottom: 10 })
              .animation({ duration: 200 })
          }
          .backgroundColor(this.currentTab === 0 ? this.primary : '#EFEFEF')
          .borderRadius(22).margin({ right: 2 })
          .onClick(() => { this.currentTab = 0; })

          Column() {
            Text('粉丝').fontSize(14)
              .fontWeight(this.currentTab === 1 ? 600 : 400)
              .fontColor(this.currentTab === 1 ? '#FFFFFF' : this.textMuted)
              .padding({ left: 28, right: 28, top: 10, bottom: 10 })
              .animation({ duration: 200 })
          }
          .backgroundColor(this.currentTab === 1 ? this.primary : '#EFEFEF')
          .borderRadius(22).margin({ left: 2 })
          .onClick(() => { this.currentTab = 1; })
        }
        .backgroundColor('#EFEFEF').borderRadius(22).padding(3)

        Blank()
      }
      .width('100%').height(60).padding({ left: 20, right: 20 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%').backgroundColor(this.surface)
    .border({ width: { bottom: 0.5 }, color: this.divider })
  }
}
