/**
 * 首页页面
 * 负责轮播图、最近浏览、新建攻略、AI 入口和推荐攻略列表。
 */
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { common } from '@kit.AbilityKit';
import { createGuide, getAllGuides, getAllTips, getRecentViewRecords, getTipsByRegion, initDatabase, RecentViewRecord, SimpleTip } from './TravelDataStore';

@Entry
@Component
struct HomePage {
  /**
   * 轮播图当前索引，以及轮播文字内容。
   */
  @State bannerIndex: number = 0;
  private bannerTexts: string[] = ['现已上架 Banana Store', '发现更多精彩攻略', 'AI 智能行程规划'];
  private bannerSubs: string[] = ['探索世界，从这里开始', '海量真实旅行体验分享', '一键生成专属行程'];

  /**
   * 最近攻略卡片显示的数据。
   */
  @State guideId: number = 0;
  @State guideName: string = '暂无攻略';
  @State guideRegion: string = '-';
  @State placeCount: number = 0;

  /**
   * 最近浏览：保留旧的单条字段，同时用 recentViews 展示多条历史记录。
   */
  @State recentViewId: number = 0;
  @State recentViewName: string = '暂无浏览';
  @State recentViewRegion: string = '';
  @State recentViewPlaces: number = 0;
  @State recentViewSourceType: string = 'guide';
  @State recentViews: RecentViewRecord[] = [];

  /**
   * 首页推荐攻略数据，拆成左右两列做瀑布流。
   */
  @State allTips: SimpleTip[] = [];
  /**
   * 瀑布流布局：左列和右列
   */
  @State leftColumnTips: SimpleTip[] = [];
  @State rightColumnTips: SimpleTip[] = [];

  /**
   * 城市筛选。
   */
  @State cityIndex: number = 0;
  private cities: string[] = ['全部', '青岛', '北京', '南京', '杭州', '成都', '上海'];

  /**
   * 新建攻略弹窗相关状态。
   */
  @State navIndex: number = 0;
  @State showCreate: boolean = false;
  @State newName: string = '';
  @State newRegion: string = '';
  @State isCreatingGuide: boolean = false;
  private regions: string[] = ['青岛', '北京', '南京', '杭州', '成都'];

  /**
   * 页面颜色配置，保持黑白高级主题。
   */
  private primary: string = '#111111';
  private accentBlue: string = '#1677FF';
  private bg: string = '#F6F6F6';
  private surface: string = '#FFFFFF';
  private textMain: string = '#111111';
  private textBody: string = '#333333';
  private textMuted: string = '#777777';
  private divider: string = '#E6E6E6';
  private bannerTimer: number = -1;

  /**
   * 页面进入时初始化数据库、启动轮播、加载首页数据。
   */
  async aboutToAppear() {
    if (this.bannerTimer < 0) {
      this.bannerTimer = setInterval(() => {
        this.bannerIndex = (this.bannerIndex + 1) % this.bannerTexts.length;
      }, 3000);
    }
    await initDatabase(getContext(this) as common.UIAbilityContext);
    await this.loadRecentGuide();
    await this.loadRecentView();
    await this.loadTips();
  }

  /**
   * 页面离开时清除定时器，避免后台继续轮播。
   */
  aboutToDisappear() {
    if (this.bannerTimer >= 0) {
      clearInterval(this.bannerTimer);
      this.bannerTimer = -1;
    }
  }

  /**
   * 页面重新显示时刷新最近攻略和最近浏览。
   */
  async onPageShow() {
    await initDatabase(getContext(this) as common.UIAbilityContext);
    await this.loadRecentGuide();
    await this.loadRecentView();
  }

  /**
   * 按城市加载推荐攻略。
   */
  async loadTips(region?: string) {
    try {
      if (!region || region === '全部' || region.length === 0) {
        this.allTips = await getAllTips();
      } else {
        this.allTips = await getTipsByRegion(region);
      }
      this.distributeTips();
    } catch (e) {
      this.allTips = [];
      this.leftColumnTips = [];
      this.rightColumnTips = [];
    }
  }

  /**
   * 把推荐攻略分成左右两列，实现瀑布流布局。
   */
  distributeTips() {
    const left: SimpleTip[] = [];
    const right: SimpleTip[] = [];

    for (let i = 0; i < this.allTips.length; i++) {
      if (left.length <= right.length) {
        left.push(this.allTips[i]);
      } else {
        right.push(this.allTips[i]);
      }
    }
    this.leftColumnTips = left;
    this.rightColumnTips = right;
  }

  /**
   * 加载最近创建或更新的攻略，用在左侧黑色卡片。
   */
  async loadRecentGuide() {
    try {
      const guides = await getAllGuides();
      if (guides.length > 0) {
        const g = guides[0];
        this.guideId = g.id;
        this.guideName = g.name;
        this.guideRegion = g.region || '未知';
        this.placeCount = g.places;
      }
    } catch (e) {
      // 攻略列表加载失败不影响 tips 显示
    }
  }

  /**
   * 加载多条最近浏览记录，用在首页最近浏览横向列表。
   */
  async loadRecentView() {
    try {
      const records: RecentViewRecord[] = await getRecentViewRecords(5);
      this.recentViews = records;
      if (records.length > 0) {
        const record = records[0];
        this.recentViewId = record.guideId;
        this.recentViewName = record.title;
        this.recentViewRegion = record.region;
        this.recentViewPlaces = record.places;
        this.recentViewSourceType = record.itemType;
      } else {
        this.resetRecentView();
      }
    } catch (e) {
      this.resetRecentView();
    }
  }

  /**
   * 没有浏览历史或加载失败时，清空最近浏览显示。
   */
  resetRecentView() {
    this.recentViews = [];
    this.recentViewId = 0;
    this.recentViewName = '暂无浏览';
    this.recentViewRegion = '';
    this.recentViewPlaces = 0;
    this.recentViewSourceType = 'guide';
  }

  /**
   * 控制新建攻略弹窗显示/隐藏。
   */
  setCreateDialogVisible(visible: boolean) {
    animateTo({ duration: 240, curve: visible ? Curve.EaseOut : Curve.EaseIn }, () => {
      this.showCreate = visible;
    });
  }

  /**
   * 首页主体结构：轮播、功能卡片、AI 卡片、推荐列表和底部导航。
   */
  build() {
    Stack() {
      Column() {
        Scroll() {
          Column() {
            this.buildBanner()
            this.buildCards()
            this.buildAI()
            this.buildRecommend()
            this.buildTipsWaterfall()
          }.width('100%').padding({ bottom: 24 })
        }.layoutWeight(1).scrollBar(BarState.Off)
        this.buildNav()
      }.width('100%').height('100%').backgroundColor(this.bg)
      if (this.showCreate) { this.buildCreateDialog() }
    }.width('100%').height('100%')
  }

  /**
   * 轮播图
   */
  /**
   * 首页顶部轮播图。
   */
  @Builder
  buildBanner() {
    Column() {
      Stack() {
        Column().width('100%').height(240).backgroundColor('#111111')

        Column() {
          Row() {
            Text('旅行攻略').fontSize(12).fontColor('rgba(255,255,255,0.52)').letterSpacing(2)
            Blank()
            Text('0' + (this.bannerIndex + 1).toString()).fontSize(12).fontColor('rgba(255,255,255,0.42)')
          }.width('100%').margin({ top: 48 })

          Text(this.bannerTexts[this.bannerIndex])
            .fontSize(34).fontWeight(900).fontColor('#FFFFFF')
            .margin({ top: 28, bottom: 10 }).animation({ duration: 500, curve: Curve.EaseInOut })

          Text(this.bannerSubs[this.bannerIndex])
            .fontSize(15).fontColor('rgba(255,255,255,0.58)')
            .letterSpacing(0.5).animation({ duration: 500, curve: Curve.EaseInOut })

          Blank()

          Row({ space: 8 }) {
            ForEach(this.bannerTexts, (_: string, i: number) => {
              Column()
                .height(3).borderRadius(1.5)
                .width(this.bannerIndex === i ? 34 : 10)
                .backgroundColor(this.bannerIndex === i ? '#FFFFFF' : 'rgba(255,255,255,0.24)')
                .animation({ duration: 350, curve: Curve.EaseInOut })
            })
          }.margin({ bottom: 30 })
        }
        .width('100%').height('100%').padding({ left: 28, right: 28 })
        .justifyContent(FlexAlign.Start).alignItems(HorizontalAlign.Start)
      }
      .width('100%').height(240).clip(true)
      .borderRadius({ bottomLeft: 28, bottomRight: 28 })
      .shadow({ radius: 22, color: 'rgba(0,0,0,0.14)', offsetY: 8 })
    }.width('100%').height(240)
  }

  /**
   * 功能卡片
   */
  /**
   * 首页两列功能卡片：最近攻略 + 最近浏览/新建攻略。
   */
  @Builder
  buildCards() {
    Row() {
      Column() {
        Row() {
          Text('最近攻略').fontSize(12).fontColor('rgba(255,255,255,0.5)').letterSpacing(1).layoutWeight(1)
          Row() {
            Circle().width(18).height(18).fill('#111111').margin({ right: -5 })
            Circle().width(18).height(18).fill('#777777').margin({ right: -5 })
            Circle().width(18).height(18).fill(this.accentBlue)
          }
        }.width('100%').margin({ bottom: 20 })
        Blank()
        Text(this.guideName).fontSize(22).fontWeight(800).fontColor('#FFFFFF')
          .margin({ bottom: 14 }).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        Row() {
          Text('地点 ' + this.guideRegion).fontSize(12).fontColor('rgba(255,255,255,0.6)')
          Blank()
          Text(this.placeCount + ' 个地点').fontSize(12).fontColor('rgba(255,255,255,0.6)')
        }.width('100%')
      }
      .width('48%').height(180).padding(20)
      .linearGradient({ direction: GradientDirection.Right, colors: [['#111111', 0], ['#2F2F2F', 1]] })
      .borderRadius(20).justifyContent(FlexAlign.SpaceBetween)
      .shadow({ radius: 18, color: 'rgba(0,0,0,0.16)', offsetY: 8 })
      .animation({ duration: 220, curve: Curve.EaseOut })
      .onClick(() => {
        if (this.guideId > 0) {
          router.pushUrl({
            url: 'pages/guide_edit_page',
            params: {
              guideId: this.guideId,
              guideName: this.guideName,
              guideRegion: this.guideRegion,
              sourceType: 'guide'
            }
          });
        }
      })

      Blank()

      Column() {
        this.buildRecentViewCard()
        this.buildCreateQuickCard()
      }
      .width('48%').height(180)
      .justifyContent(FlexAlign.SpaceBetween)
    }.width('100%').padding({ left: 16, right: 16, top: 24 })
  }

  /**
   * 最近浏览卡片，支持横向显示多条历史记录。
   */
  @Builder
  buildRecentViewCard() {
    Column() {
      Row() {
        Text('最近浏览').fontSize(12).fontWeight(600).fontColor('rgba(255,255,255,0.62)').layoutWeight(1)
        Text(this.recentViews.length > 0 ? this.recentViews.length + ' 条' : '暂无')
          .fontSize(10).fontColor('rgba(255,255,255,0.42)')
      }.width('100%').alignItems(VerticalAlign.Center).margin({ bottom: 8 })

      if (this.recentViews.length > 0) {
        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.recentViews, (record: RecentViewRecord) => {
              this.buildRecentViewItem(record)
            })
          }
        }
        .width('100%')
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      } else {
        Text('打开攻略后会显示在这里')
          .fontSize(11).fontColor('rgba(255,255,255,0.52)')
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
      }
    }
    .width('100%').height(100).padding({ left: 14, right: 12, top: 12, bottom: 12 })
    .linearGradient({ direction: GradientDirection.Right, colors: [['#111111', 0], ['#2F2F2F', 1]] })
    .borderRadius(18)
    .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Start)
    .shadow({ radius: 14, color: 'rgba(0,0,0,0.14)', offsetY: 5 })
    .animation({ duration: 220, curve: Curve.EaseOut })
  }

  /**
   * 最近浏览中的单个历史记录卡片。
   */
  @Builder
  buildRecentViewItem(record: RecentViewRecord) {
    Column() {
      Text(record.title)
        .fontSize(13).fontWeight(700).fontColor('#FFFFFF')
        .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(record.region + ' · ' + record.places + ' 个地点')
        .fontSize(10).fontColor('rgba(255,255,255,0.52)')
        .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 4 })
    }
    .width(128)
    .height(48)
    .padding({ left: 10, right: 10 })
    .backgroundColor('rgba(255,255,255,0.12)')
    .borderRadius(14)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Start)
    .onClick(() => {
      router.pushUrl({
        url: 'pages/guide_edit_page',
        params: {
          guideId: record.guideId,
          guideName: record.title,
          guideRegion: record.region,
          sourceType: record.itemType
        }
      });
    })
  }

  /**
   * 快速新建攻略按钮卡片。
   */
  @Builder
  buildCreateQuickCard() {
    Row() {
      Column() {
        Image($r('app.media.ic_plus')).width(20).height(20)
      }
      .width(40).height(40).backgroundColor(this.surface).borderRadius(20)
      .border({ width: 1.5, color: this.divider })
      .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
      .margin({ right: 12 })

      Column() {
        Text('新建攻略').fontSize(15).fontWeight(700).fontColor('#FFFFFF')
        Text('开启新旅程').fontSize(10).fontColor('rgba(255,255,255,0.62)').margin({ top: 3 })
      }.layoutWeight(1).alignItems(HorizontalAlign.Start)
    }
    .width('100%').height(72).padding({ left: 14, right: 14 })
    .linearGradient({ direction: GradientDirection.Right, colors: [['#111111', 0], ['#2F2F2F', 1]] })
    .borderRadius(18)
    .alignItems(VerticalAlign.Center)
    .shadow({ radius: 14, color: 'rgba(0,0,0,0.14)', offsetY: 5 })
    .animation({ duration: 220, curve: Curve.EaseOut })
    .onClick(() => { this.setCreateDialogVisible(true); })
  }

  /**
   * AI 卡片
   */
  /**
   * AI 智能解析入口卡片。
   */
  @Builder
  buildAI() {
    Row() {
      Column() {
        Row() {
          Text('AI').fontSize(24).fontWeight(900).fontColor('#FFFFFF')
          Text('智能解析').fontSize(15).fontColor('rgba(255,255,255,0.7)').margin({ left: 10 }).fontWeight(500)
        }
        Text('粘贴链接，自动识别旅行地点')
          .fontSize(12).fontColor('rgba(255,255,255,0.35)').margin({ top: 6 }).letterSpacing(0.3)
      }.layoutWeight(1)

      Image($r('app.media.ic_next_white')).width(24).height(24)
    }
    .width('92%').height(76).padding({ left: 24, right: 20 })
    .linearGradient({ direction: GradientDirection.Right, colors: [['#111111', 0], ['#2F2F2F', 1]] })
    .borderRadius(18).margin({ left: 16, right: 16, top: 20 })
    .alignItems(VerticalAlign.Center)
    .shadow({ radius: 18, color: 'rgba(0,0,0,0.14)', offsetY: 7 })
    .animation({ duration: 260, curve: Curve.EaseOut })
    .onClick(() => { router.pushUrl({ url: 'pages/ai_analysis_page' }); })
  }

  /**
   * 攻略列表
   */
  /**
   * 推荐区域标题和城市筛选栏。
   */
  @Builder
  buildRecommend() {
    Column() {
      Row() {
        Text('推荐').fontSize(18).fontWeight(700).fontColor(this.textMain)
        Blank()
        Image($r('app.media.ic_search')).width(24).height(24).margin({ right: 8 })
          .onClick(() => { router.pushUrl({ url: 'pages/search_page' }); })
      }.width('100%').height(48).padding({ left: 16, right: 16 }).alignItems(VerticalAlign.Center)

      Scroll() {
        Row() {
          ForEach(this.cities, (city: string, i: number) => {
            Text(city).fontSize(13).fontWeight(this.cityIndex === i ? 600 : 400)
              .fontColor(this.cityIndex === i ? '#FFFFFF' : this.textBody)
              .backgroundColor(this.cityIndex === i ? this.primary : this.surface)
              .padding({ left: 18, right: 18, top: 9, bottom: 9 })
              .borderRadius(20).margin({ right: 10 })
              .border(this.cityIndex === i ? { width: 0 } : { width: 0.5, color: this.divider })
              .shadow(this.cityIndex === i ? { radius: 8, color: 'rgba(0,0,0,0.14)', offsetY: 2 } : { radius: 0 })
              .scale({ x: this.cityIndex === i ? 1.04 : 1, y: this.cityIndex === i ? 1.04 : 1 })
              .animation({ duration: 180, curve: Curve.EaseOut })
          .onClick(() => { 
                this.cityIndex = i; 
                this.loadTips(i === 0 ? undefined : city).then(() => {}).catch(() => {}); 
              })
          })
        }.padding({ left: 16, right: 16 })
      }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%').margin({ top: 8, bottom: 20 })
    }.width('100%')
  }

  /**
   * 推荐关注 · 攻略瀑布流
   */
  /**
   * 推荐攻略瀑布流列表。
   */
  @Builder
  buildTipsWaterfall() {
    Column() {
      if (this.leftColumnTips.length > 0 || this.rightColumnTips.length > 0) {
        /**
         * 真正的瀑布流布局
         */
        Row() {
          Column({ space: 12 }) {
            ForEach(this.leftColumnTips, (tip: SimpleTip) => {
              this.buildTipCard(tip)
            })
          }.layoutWeight(1)

          Blank().width(10)

          Column({ space: 12 }) {
            ForEach(this.rightColumnTips, (tip: SimpleTip) => {
              this.buildTipCard(tip)
            })
          }.layoutWeight(1)
        }.width('100%')
      } else {
        /**
         * 无数据时显示提示
         */
        Column() {
          Text('暂无攻略数据').fontSize(14).fontColor(this.textMuted)
            .margin({ top: 40, bottom: 40 })
        }.width('100%').justifyContent(FlexAlign.Center)
      }
    }.width('100%').padding({ left: 16, right: 16, top: 24 })
  }

  /**
   * 单张推荐攻略卡片，点击后进入攻略编辑页的访客视角。
   */
  @Builder
  buildTipCard(tip: SimpleTip) {
    Column() {
      /**
       * 封面区域（高度根据内容自适应）
       */
      Stack({ alignContent: Alignment.TopStart }) {
        this.buildGuideCover(tip.id, tip.region, tip.title, 180 + (tip.id % 3) * 40)
  
        /**
         * 共创标签
         */
        if (tip.coCreators && tip.coCreators > 0) {
          Text(' ' + tip.coCreators + '人共创')
            .fontSize(10).fontColor('#FFFFFF').fontWeight(500)
            .backgroundColor('rgba(17,17,17,0.82)')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(8)
            .position({ x: 8, y: 8 })
        }
      }.width('100%').clip(true).borderRadius({ topLeft: 12, topRight: 12 })
  
      /**
       * 信息区域
       */
      Column() {
        Text(tip.title).fontSize(14).fontWeight(600).fontColor(this.textMain)
          .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%').margin({ bottom: 4 })
  
        Row() {
          Text(tip.time || '').fontSize(11).fontColor(this.textMuted)
        }.width('100%')
      }.width('100%').padding({ left: 10, right: 10, top: 8, bottom: 10 })
    }
    .width('100%')
    .backgroundColor(this.surface)
    .borderRadius(12)
    .shadow({ radius: 4, color: 'rgba(0,0,0,0.08)', offsetY: 2 })
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 12 })))
    .onClick(() => {
      router.pushUrl({
        url: 'pages/guide_edit_page',
        params: { guideId: tip.id, guideName: tip.title, guideRegion: tip.region, sourceType: 'tip' }
      });
    })
  }

  /**
   * 攻略封面：用内置 SVG 封面资源代替灰色占位。
   */
  @Builder
  buildGuideCover(id: number, region: string, title: string, heightValue: number) {
    if (region === '青岛' || region === '三亚') {
      Image($r('app.media.cover_coast')).width('100%').height(heightValue).objectFit(ImageFit.Cover)
    } else if (region === '上海' || title.indexOf('夜') >= 0) {
      Image($r('app.media.cover_night')).width('100%').height(heightValue).objectFit(ImageFit.Cover)
    } else if (region === '成都' || title.indexOf('美食') >= 0) {
      Image($r('app.media.cover_food')).width('100%').height(heightValue).objectFit(ImageFit.Cover)
    } else if (region === '北京' || region === '南京' || region === '杭州' || region === '西安') {
      Image($r('app.media.cover_arch')).width('100%').height(heightValue).objectFit(ImageFit.Cover)
    } else if (id % 5 === 0) {
      Image($r('app.media.cover_mountain')).width('100%').height(heightValue).objectFit(ImageFit.Cover)
    } else if (id % 2 === 0) {
      Image($r('app.media.cover_city')).width('100%').height(heightValue).objectFit(ImageFit.Cover)
    } else if (id % 3 === 0) {
      Image($r('app.media.cover_grid')).width('100%').height(heightValue).objectFit(ImageFit.Cover)
    } else {
      Image($r('app.media.cover_route')).width('100%').height(heightValue).objectFit(ImageFit.Cover)
    }
  }

  /**
   * 新建弹窗
   */
  /**
   * 新建攻略弹窗：输入攻略名称和地区后写入数据库。
   */
  @Builder
  buildCreateDialog() {
    Column() {
      Column().width('100%').layoutWeight(1).backgroundColor('rgba(31,45,61,0.42)')
        .onClick(() => { this.setCreateDialogVisible(false); })

      Column() {
        Column().width(40).height(4).backgroundColor('#D0D0D0').borderRadius(2).margin({ bottom: 20 })

        Row() {
          Text('新建攻略').fontSize(22).fontWeight(700).fontColor(this.textMain).layoutWeight(1)
          Image($r('app.media.ic_close')).width(18).height(18).margin({ left: 9, right: 9, top: 9, bottom: 9 })
            .backgroundColor('#EFEFEF').borderRadius(18)
            .onClick(() => { this.setCreateDialogVisible(false); })
        }.width('100%').margin({ bottom: 28 })

        Text('地区').fontSize(14).fontWeight(600).fontColor(this.textBody)
          .letterSpacing(1).width('100%').margin({ bottom: 14 })

        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.regions, (r: string) => {
            Text(r).fontSize(14).fontWeight(this.newRegion === r ? 600 : 400)
              .fontColor(this.newRegion === r ? '#FFF' : this.textMain)
              .backgroundColor(this.newRegion === r ? this.primary : this.surface)
              .padding({ left: 22, right: 22, top: 11, bottom: 11 })
              .borderRadius(22)
              .border({ width: this.newRegion === r ? 0 : 0.5, color: this.divider })
              .margin({ right: 10, bottom: 10 })
          .shadow(this.newRegion === r ? { radius: 6, color: 'rgba(0,0,0,0.14)', offsetY: 2 } : { radius: 0 })
              .onClick(() => { this.newRegion = r; })
          })
        }.width('100%').margin({ bottom: 28 })

        Text('攻略名称').fontSize(14).fontWeight(600).fontColor(this.textBody)
          .letterSpacing(1).width('100%').margin({ bottom: 14 })

        TextInput({ placeholder: '请输入攻略名称', text: this.newName })
          .width('100%').height(52).backgroundColor('#F7FCFF').borderRadius(16)
          .border({ width: 0.5, color: this.divider })
          .padding({ left: 18, right: 18 }).fontSize(15)
          .onChange((v: string) => { this.newName = v; }).margin({ bottom: 36 })

        Button(this.isCreatingGuide ? '创建中...' : '立即创建')
          .width('100%').height(54).backgroundColor(this.primary).borderRadius(27)
          .fontSize(16).fontColor('#FFFFFF').fontWeight(600)
          .shadow({ radius: 16, color: 'rgba(0,0,0,0.16)', offsetY: 6 })
          .enabled(!this.isCreatingGuide)
          .onClick(async () => {
            if (this.isCreatingGuide) {
              return;
            }
            this.isCreatingGuide = true;
            const guideName = this.newName.trim() || '新建攻略';
            const guideRegion = this.newRegion.trim() || '未选择';
            try {
              const guideId = await createGuide(guideName, guideRegion);
              promptAction.showToast({ message: '攻略已创建' });
              this.setCreateDialogVisible(false);
              await this.loadRecentGuide();
              router.pushUrl({
                url: 'pages/guide_edit_page',
                params: { guideId: guideId, guideName: guideName, guideRegion: guideRegion, sourceType: 'guide' }
              });
              this.newName = '';
              this.newRegion = '';
            } finally {
              this.isCreatingGuide = false;
            }
          })
      }
      .width('100%').padding({ left: 24, right: 24, top: 24 })
      .backgroundColor(this.surface).borderRadius({ topLeft: 28, topRight: 28 })
      .alignItems(HorizontalAlign.Start)
    }.width('100%').height('100%').zIndex(100)
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 44 })))
  }

  /**
   * 底部导航
   */
  /**
   * 底部导航栏：首页和我的。
   */
  @Builder
  buildNav() {
    Row() {
      Column() {
        Image($r('app.media.ic_home')).width(22).height(22)
          .scale({ x: this.navIndex === 0 ? 1.1 : 1, y: this.navIndex === 0 ? 1.1 : 1 })
          .animation({ duration: 180, curve: Curve.EaseOut })
        if (this.navIndex === 0) {
          Column().width(4).height(4).borderRadius(2).backgroundColor(this.primary).margin({ top: 2 })
        } else {
          Text('首页').fontSize(10).fontColor('#BBB').margin({ top: 1 })
        }
      }.layoutWeight(1).justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
      .onClick(() => { this.navIndex = 0; })

      Column() {
        Image($r('app.media.ic_user')).width(22).height(22)
          .scale({ x: this.navIndex === 1 ? 1.1 : 1, y: this.navIndex === 1 ? 1.1 : 1 })
          .animation({ duration: 180, curve: Curve.EaseOut })
        if (this.navIndex === 1) {
          Column().width(4).height(4).borderRadius(2).backgroundColor(this.primary).margin({ top: 2 })
        } else {
          Text('我的').fontSize(10).fontColor('#BBB').margin({ top: 1 })
        }
      }.layoutWeight(1).justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
      .onClick(() => { this.navIndex = 1; router.pushUrl({ url: 'pages/person_page' }); })
    }
    .width('100%').height(64).backgroundColor(this.surface)
    .border({ width: { top: 0.5 }, color: this.divider })
  }
}
