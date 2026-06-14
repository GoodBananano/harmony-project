/**
 * 搜索页面
 * 搜索攻略、地点、用户等
 */
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { common } from '@kit.AbilityKit';
import { getAllGuides, getAllPlaces, getAllTips, initDatabase, SimpleGuide, SimplePlace, SimpleTip } from './TravelDataStore';

/**
 * 搜索结果类型
 */
interface SearchResult {
  id: number;
  type: string;  // guide, place, user
  title: string;
  subtitle: string;
  coverColor: string;
  guideId?: number;
  guideName?: string;
  guideRegion?: string;
  sourceType?: string;
}

@Entry
@Component
struct GuideSearchPage {
  /**
   * 搜索关键词
   */
  @State searchKeyword: string = '';
  /**
   * 搜索结果
   */
  @State searchResults: SearchResult[] = [];
  /**
   * 是否有搜索结果
   */
  @State hasSearched: boolean = false;
  @State isSearching: boolean = false;

  /**
   * 热门搜索
   */
  private hotSearches: string[] = [
    '北京', '上海', '成都', '杭州', '西安', '重庆',
    '三亚', '厦门', '大理', '丽江', '青岛', '南京'
  ];

  /**
   * 最近搜索
   */
  @State recentSearches: string[] = ['故宫', '长城', '西湖'];

  /**
   * 统一配色
   */
  private primaryColor: string = '#111111';
  private bgColor: string = '#F6F6F6';
  private textPrimary: string = '#102033';
  private textSecondary: string = '#5B6B7C';

  async aboutToAppear() {
    // 搜索需要读取真实攻略、地点和推荐数据，所以进入页面先初始化数据库。
    await initDatabase(getContext(this) as common.UIAbilityContext);
  }

  /**
   * 页面主体：上面是搜索栏，下面根据状态显示搜索结果或搜索建议。
   */
  build() {
    Column() {
      // 顶部搜索栏
      this.buildSearchBar()

      /**
       * 内容区域
       */
      if (this.hasSearched) {
        // 搜索结果
        this.buildSearchResults()
      } else {
        // 搜索建议
        this.buildSearchSuggestions()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.bgColor)
  }

  /**
   * 构建搜索栏
   */
  @Builder
  buildSearchBar() {
    Row() {
      // 返回按钮
      Image($r('app.media.ic_back'))
        .width(22)
        .height(22)
        .margin({ left: 9, right: 9, top: 9, bottom: 9 })
        .onClick(() => {
          router.back();
        })

      // 搜索输入框
      TextInput({ placeholder: '搜索攻略、地点、用户...', text: this.searchKeyword })
        .layoutWeight(1)
        .height(40)
        .backgroundColor('#F7FCFF')
        .borderRadius(20)
        .padding({ left: 16, right: 16 })
        .fontSize(14)
        .onChange((value: string) => {
          this.searchKeyword = value;
          if (value.trim()) {
            this.performSearch().then(() => {}).catch(() => {});
          } else {
            this.hasSearched = false;
            this.searchResults = [];
          }
        })

      // 搜索按钮
      Text('搜索')
        .fontSize(14)
        .fontColor(this.primaryColor)
        .fontWeight(FontWeight.Medium)
        .padding({ left: 12 })
        .onClick(() => {
          this.performSearch().then(() => {}).catch(() => {});
        })
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 16 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#FFFFFF')
  }

  /**
   * 构建搜索结果
   */
  /**
   * 搜索结果列表：输入关键词后显示。
   */
  @Builder
  buildSearchResults() {
    if (this.isSearching) {
      Column() {
        Text('搜索中...')
          .fontSize(14)
          .fontColor(this.textSecondary)
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    } else if (this.searchResults.length > 0) {
      List({ space: 1 }) {
        ForEach(this.searchResults, (result: SearchResult) => {
          ListItem() {
            Row() {
              /**
               * 图标
               */
              Column() {
                Image(result.type === 'guide' ? $r('app.media.ic_guide') : result.type === 'place' ? $r('app.media.ic_place') : $r('app.media.ic_user'))
                  .width(24)
                  .height(24)
              }
              .width(48)
              .height(48)
              .backgroundColor(result.coverColor)
              .borderRadius(8)
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
              .margin({ right: 12 })

              /**
               * 信息
               */
              Column() {
                Text(result.title)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.textPrimary)

                Text(result.subtitle)
                  .fontSize(12)
                  .fontColor(this.textSecondary)
                  .margin({ top: 4 })
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 14, bottom: 14 })
            .backgroundColor('#FFFFFF')
            .onClick(() => { this.openResult(result); })
          }
        })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    } else {
      Column() {
        Text('未找到相关结果')
          .fontSize(14)
          .fontColor(this.textSecondary)
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
  }

  /**
   * 构建搜索建议
   */
  /**
   * 搜索建议：还没有搜索时显示最近搜索和热门搜索。
   */
  @Builder
  buildSearchSuggestions() {
    Scroll() {
      Column() {
        /**
         * 最近搜索
         */
        if (this.recentSearches.length > 0) {
          Column() {
            Row() {
              Text('最近搜索')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.textPrimary)
                .layoutWeight(1)

              Text('清除')
                .fontSize(13)
                .fontColor(this.textSecondary)
                .onClick(() => {
                  this.recentSearches = [];
                })
            }
            .width('100%')
            .margin({ bottom: 12 })

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.recentSearches, (item: string) => {
                Text(item)
                  .fontSize(13)
                  .fontColor(this.textPrimary)
                  .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                  .backgroundColor('#EFEFEF')
                  .borderRadius(16)
                  .margin({ right: 10, bottom: 10 })
                  .onClick(() => {
                    this.searchKeyword = item;
                    this.performSearch().then(() => {}).catch(() => {});
                  })
              })
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })
          .alignItems(HorizontalAlign.Start)
          .backgroundColor('#FFFFFF')
          .margin({ bottom: 8 })
        }

        /**
         * 热门搜索
         */
        Column() {
          Text('热门搜索')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.textPrimary)
            .width('100%')
            .margin({ bottom: 12 })

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.hotSearches, (item: string, index: number) => {
              Row() {
                Text(`${index + 1}`)
                  .fontSize(12)
                  .fontColor(index < 3 ? this.primaryColor : this.textSecondary)
                  .fontWeight(index < 3 ? FontWeight.Bold : FontWeight.Normal)
                  .width(20)

                Text(item)
                  .fontSize(13)
                  .fontColor(this.textPrimary)
              }
              .width('33%')
              .padding({ top: 10, bottom: 10 })
              .onClick(() => {
                this.searchKeyword = item;
                this.performSearch().then(() => {}).catch(() => {});
              })
            })
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16 })
        .alignItems(HorizontalAlign.Start)
        .backgroundColor('#FFFFFF')
      }
    }
    .width('100%')
    .scrollBar(BarState.Off)
  }

  /**
   * 执行搜索
   */
  async performSearch() {
    // 搜索的核心流程：
    // 1. 校验关键词；
    // 2. 查询攻略、地点、推荐攻略；
    // 3. 统一转换成 SearchResult 给列表展示。
    const keyword = this.searchKeyword.trim();
    if (!keyword) {
      this.hasSearched = false;
      promptAction.showToast({ message: '请输入搜索关键词' });
      return;
    }

    this.hasSearched = true;
    this.isSearching = true;
    await initDatabase(getContext(this) as common.UIAbilityContext);

    try {
      const lowerKeyword = keyword.toLowerCase();
      const guides = await getAllGuides();
      const places = await getAllPlaces();
      const tips = await getAllTips();
      const guideMap: Map<number, SimpleGuide> = new Map();
      guides.forEach((guide: SimpleGuide) => {
        guideMap.set(guide.id, guide);
      });

      const results: SearchResult[] = [];
      guides.forEach((guide: SimpleGuide) => {
        if (this.matchesKeyword([guide.name, guide.region], lowerKeyword)) {
          results.push({
            id: guide.id,
            type: 'guide',
            title: guide.name,
            subtitle: `${guide.region} · ${guide.places}个地点`,
            coverColor: '#EFEFEF',
            guideId: guide.id,
            guideName: guide.name,
            guideRegion: guide.region,
            sourceType: 'guide'
          });
        }
      });

      places.forEach((place: SimplePlace) => {
        if (this.matchesKeyword([place.name, place.address, place.description || ''], lowerKeyword)) {
          const guide = guideMap.get(place.guideId || 0);
          results.push({
            id: place.id,
            type: 'place',
            title: place.name,
            subtitle: `${place.address} · ${guide ? guide.name : '地点'}`,
            coverColor: '#E6E6E6',
            guideId: place.guideId,
            guideName: guide ? guide.name : undefined,
            guideRegion: guide ? guide.region : undefined,
            sourceType: 'guide'
          });
        }
      });

      tips.forEach((tip: SimpleTip) => {
        if (this.matchesKeyword([tip.title, tip.region, tip.author], lowerKeyword)) {
          results.push({
            id: tip.id,
            type: 'guide',
            title: tip.title,
            subtitle: `${tip.region} · ${tip.author}${tip.time ? ' · ' + tip.time : ''}`,
            coverColor: '#F7FCFF',
            guideId: tip.id,
            guideName: tip.title,
            guideRegion: tip.region,
            sourceType: 'tip'
          });
        }
      });

      this.searchResults = results.slice(0, 30);
      promptAction.showToast({ message: this.searchResults.length > 0 ? '已更新搜索结果' : '没有找到相关内容' });
    } finally {
      this.isSearching = false;
    }

    // 添加到最近搜索
    if (!this.recentSearches.includes(keyword)) {
      this.recentSearches.unshift(keyword);
      if (this.recentSearches.length > 5) {
        this.recentSearches.pop();
      }
    }
  }

  matchesKeyword(values: string[], keyword: string): boolean {
    // 只要任意字段包含关键词，就认为这条数据匹配。
    return values.some((value: string) => value.toLowerCase().includes(keyword));
  }

  openResult(result: SearchResult) {
    /**
     * 搜索结果可能是攻略，也可能是地点；地点也会跳转到所属攻略。
     */
    if (result.type === 'guide' || result.type === 'place') {
      router.pushUrl({
        url: 'pages/guide_edit_page',
        params: {
          guideId: result.guideId || result.id,
          guideName: result.guideName || result.title,
          guideRegion: result.guideRegion || '',
          sourceType: result.sourceType || 'guide'
        }
      });
    }
  }
}
