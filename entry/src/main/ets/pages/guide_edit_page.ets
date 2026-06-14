/**
 * 攻略编辑页面
 * 负责攻略封面、地点分组、地点详情、拖动排序、发布删除和点赞收藏。
 */
import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import promptAction from '@ohos.promptAction';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import {
  createGuide,
  createPlace,
  createPlaceGroup,
  deleteGuideForever,
  deletePlace,
  deletePlaceGroup,
  getGroupsWithPlacesByGuideId,
  getGuideById,
  initDatabase,
  isGuideFavorited,
  isGuideLiked,
  recordGuideView,
  renamePlaceGroup,
  SimpleGroup,
  SimplePlace,
  toggleGuideFavorite,
  toggleGuideLike,
  updateGuideCoverImage,
  updateGuideName,
  updateGuideStatus,
  updatePlace,
  updatePlaceCategory,
  updatePlacesSortOrder
} from './TravelDataStore';

/**
 * 攻略编辑页：本项目功能最多的页面。
 * 主要负责攻略名称、封面、分组、地点、点赞收藏、保存发布删除等操作。
 */
@Entry
@Component
struct GuideEditPage {
  /**
   * 攻略基本信息，从路由参数或数据库中读取。
   */
  @State guideId: number = 0;
  @State guideName: string = '攻略详情';
  @State guideRegion: string = '';
  @State guideStatus: number = 0;
  @State guideUpdatedAt: number = 0;
  @State guideCoverImage: string = '';

  /**
   * 分组和地点列表。placesMap 的 key 是 groupId，value 是该分组下的地点数组。
   */
  @State groupNames: string[] = ['总览'];
  @State currentGroup: number = 0;
  @State dbGroups: SimpleGroup[] = [];
  @State placesMap: Map<number, SimplePlace[]> = new Map();

  /**
   * 分组弹窗、攻略名称弹窗、发布确认弹窗相关状态。
   */
  @State showGroupDialog: boolean = false;
  @State showEditGroup: boolean = false;
  @State editGroupIndex: number = -1;
  @State editGroupName: string = '';
  @State showEditGuideName: boolean = false;
  @State editGuideName: string = '';
  @State showStatusConfirm: boolean = false;
  @State pendingStatus: number = 0;

  /**
   * 地点新增/编辑弹窗相关状态，保存表单里的每个字段。
   */
  @State showPlaceDialog: boolean = false;
  @State showCategoryMenu: boolean = false;
  @State editingPlaceId: number = 0;
  @State categoryPlaceId: number = 0;
  @State placeName: string = '';
  @State placeAddress: string = '';
  @State placeDescription: string = '';
  @State placeDuration: string = '';
  @State placeCost: string = '';
  @State placeRating: string = '';
  @State placeOpeningHours: string = '';
  @State placePhone: string = '';
  @State placeImageUri: string = '';
  @State placeGroupIndex: number = 0;
  @State isSavingPlace: boolean = false;

  /**
   * 底部面板、拖动排序、点赞收藏、访客/本人模式相关状态。
   */
  @State panelExpanded: boolean = false;
  @State draggingPlaceId: number = 0;
  @State dragStartIndex: number = -1;
  @State dragOffsetY: number = 0;
  @State guideLiked: boolean = false;
  @State guideFavorited: boolean = false;
  @State guideExists: boolean = false;
  @State guideSourceType: string = 'guide';
  @State expandedPlaceId: number = 0;

  /**
   * 页面统一配色。
   */
  private primary: string = '#111111';
  private accentBlue: string = '#1677FF';
  private textMain: string = '#111111';
  private textSub: string = '#777777';
  private dividerColor: string = '#E6E6E6';
  private surface: string = '#FFFFFF';
  private bg: string = '#F6F6F6';
  private cardBg: string = '#FFFFFF';
  private mutedBg: string = '#EFEFEF';
  private danger: string = '#C73535';
  private shouldSyncGuideInfo: boolean = true;

  /**
   * 页面进入时读取路由参数，初始化数据库，并加载攻略、互动和地点数据。
   */
  async aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    let hasGuideNameParam = false;
    let hasGuideRegionParam = false;
    if (params) {
      if (params['guideId']) {
        this.guideId = params['guideId'] as number;
      }
      if (params['guideName']) {
        this.guideName = params['guideName'] as string;
        hasGuideNameParam = true;
      }
      if (params['guideRegion']) {
        this.guideRegion = params['guideRegion'] as string;
        hasGuideRegionParam = true;
      }
      if (params['sourceType']) {
        this.guideSourceType = params['sourceType'] as string;
      }
    }
    if (this.guideId > 0) {
      await initDatabase(getContext(this) as common.UIAbilityContext);
      this.shouldSyncGuideInfo = !hasGuideNameParam || !hasGuideRegionParam;
      await this.loadGuideInfo();
      await this.loadGuideInteraction();
    }
    await this.loadData();
    await this.recordCurrentView();
  }

  /**
   * 加载攻略基本信息：名称、地区、状态、封面、更新时间。
   */
  async loadGuideInfo() {
    if (this.guideSourceType === 'tip') {
      this.guideExists = true;
      this.guideStatus = 1;
      this.guideCoverImage = '';
      return;
    }
    const guide = await getGuideById(this.guideId);
    if (guide !== undefined) {
      this.guideExists = true;
      this.guideStatus = guide.status;
      this.guideUpdatedAt = guide.updatedAt || guide.createdAt || 0;
      this.guideCoverImage = guide.coverImage || '';
      if (this.shouldSyncGuideInfo) {
        this.guideName = guide.name;
        this.guideRegion = guide.region;
      }
    } else {
      this.guideExists = false;
      this.guideUpdatedAt = 0;
      this.guideCoverImage = '';
    }
  }

  /**
   * 加载点赞和收藏状态。
   */
  async loadGuideInteraction() {
    if (this.guideId <= 0 || !this.canInteractGuide()) {
      this.guideLiked = false;
      this.guideFavorited = false;
      return;
    }
    this.guideLiked = await isGuideLiked(this.guideId, this.guideSourceType);
    this.guideFavorited = await isGuideFavorited(this.guideId, this.guideSourceType);
  }

  /**
   * 加载分组和地点数据。
   */
  async loadData() {
    if (this.guideSourceType === 'tip') {
      this.dbGroups = [];
      this.groupNames = ['总览'];
      this.placesMap = new Map();
      this.currentGroup = 0;
      return;
    }
    if (this.guideId > 0) {
      this.dbGroups = await getGroupsWithPlacesByGuideId(this.guideId);
      this.groupNames = ['总览'];
      this.placesMap = new Map();
      for (const group of this.dbGroups) {
        this.groupNames.push(group.name);
        this.placesMap.set(group.id, group.places || []);
      }
      this.placesMap = new Map(this.placesMap);
      if (this.currentGroup >= this.groupNames.length) {
        this.currentGroup = Math.max(0, this.groupNames.length - 1);
      }
    }
  }

  // 获取当前显示的地点；总览页会把所有分组地点合并。
  getCurrentPlaces(): SimplePlace[] {
    if (this.currentGroup === 0) {
      const all: SimplePlace[] = [];
      this.placesMap.forEach((places: SimplePlace[]) => {
        all.push(...places);
      });
      return all;
    }
    const group = this.dbGroups[this.currentGroup - 1];
    if (group === undefined) {
      return [];
    }
    return this.placesMap.get(group.id) || [];
  }

  // 获取某个分组下的地点。
  getGroupPlaces(group: SimpleGroup): SimplePlace[] {
    return this.placesMap.get(group.id) || [];
  }

  // 统计当前攻略的地点总数。
  getTotalPlaces(): number {
    let count = 0;
    this.placesMap.forEach((places: SimplePlace[]) => {
      count += places.length;
    });
    return count;
  }

  // 格式化更新时间。
  formatUpdateTime(value: number): string {
    if (value <= 0) {
      return '';
    }
    const date = new Date(value);
    return (date.getMonth() + 1).toString() + '/' + date.getDate().toString() + ' ' +
      this.padTime(date.getHours()) + ':' + this.padTime(date.getMinutes());
  }

  // 小于 10 的时间数字补 0。
  padTime(value: number): string {
    return value < 10 ? '0' + value.toString() : value.toString();
  }

  /**
   * 进入攻略时记录最近浏览，首页会显示历史记录。
   */
  async recordCurrentView() {
    if (this.guideId <= 0) {
      return;
    }
    await recordGuideView(this.guideId, this.guideSourceType, this.guideName, this.guideRegion, this.getTotalPlaces());
  }

  /**
   * 常用刷新方法：保存地点、改分组、排序后统一调用。
   */
  async refreshGuideData() {
    await this.loadData();
    await this.loadGuideInfo();
  }

  /**
   * 新增分组。
   */
  async addGroup() {
    if (this.guideId <= 0 || !this.canEditGuide()) {
      promptAction.showToast({ message: '先点击修改，复制为我的攻略' });
      return;
    }
    await createPlaceGroup(this.guideId, '分组' + this.groupNames.length);
    await this.refreshGuideData();
    this.currentGroup = this.groupNames.length - 1;
    promptAction.showToast({ message: '分组已创建' });
  }

  /**
   * 删除分组。
   */
  async removeGroup(index: number) {
    if (index > 0 && index < this.groupNames.length) {
      const group = this.dbGroups[index - 1];
      if (group === undefined) {
        return;
      }
      await deletePlaceGroup(this.guideId, group.id);
      await this.refreshGuideData();
      if (this.currentGroup >= this.groupNames.length) {
        this.currentGroup = this.groupNames.length - 1;
      }
      promptAction.showToast({ message: '分组已删除' });
    }
  }

  /**
   * 调整分组顺序，主要用于分组管理弹窗。
   */
  moveGroup(index: number, direction: number) {
    const target = index + direction;
    if (target > 0 && target < this.groupNames.length) {
      const temp = this.groupNames[index];
      this.groupNames[index] = this.groupNames[target];
      this.groupNames[target] = temp;
      this.groupNames = [...this.groupNames];
      const dbTemp = this.dbGroups[index - 1];
      this.dbGroups[index - 1] = this.dbGroups[target - 1];
      this.dbGroups[target - 1] = dbTemp;
      this.dbGroups = [...this.dbGroups];
      if (this.currentGroup === index) {
        this.currentGroup = target;
      } else if (this.currentGroup === target) {
        this.currentGroup = index;
      }
    }
  }

  /**
   * 打开新增地点弹窗，并清空表单。
   */
  openCreatePlaceDialog(groupIndex?: number) {
    this.editingPlaceId = 0;
    this.resetPlaceForm(groupIndex);
    this.setPlaceDialogVisible(true);
  }

  /**
   * 打开编辑地点弹窗，把已有地点数据填入表单。
   */
  openEditPlaceDialog(place: SimplePlace) {
    this.editingPlaceId = place.id;
    this.fillPlaceForm(place);
    const groupIndex = this.dbGroups.findIndex((group: SimpleGroup) => group.id === place.groupId);
    this.placeGroupIndex = groupIndex >= 0 ? groupIndex : 0;
    this.setPlaceDialogVisible(true);
  }

  /**
   * 清空地点表单，用于新增地点。
   */
  resetPlaceForm(groupIndex?: number) {
    this.placeName = '';
    this.placeAddress = '';
    this.placeDescription = '';
    this.placeDuration = '';
    this.placeCost = '';
    this.placeRating = '';
    this.placeOpeningHours = '';
    this.placePhone = '';
    this.placeImageUri = '';
    this.placeGroupIndex = groupIndex !== undefined ? groupIndex : this.currentGroup > 0 ? this.currentGroup - 1 : 0;
  }

  /**
   * 把地点对象填入表单，用于编辑地点。
   */
  fillPlaceForm(place: SimplePlace) {
    this.placeName = place.name;
    this.placeAddress = place.address;
    this.placeDescription = place.description || '';
    this.placeDuration = place.duration || '';
    this.placeCost = place.cost || '';
    this.placeRating = place.rating && place.rating > 0 ? place.rating.toString() : '';
    this.placeOpeningHours = place.openingHours || '';
    this.placePhone = place.phone || '';
    this.placeImageUri = place.imageUri || '';
  }

  /**
   * 根据字段名更新表单内容，多个 TextInput 共用这个方法。
   */
  updatePlaceFormField(field: string, value: string) {
    if (field === 'name') {
      this.placeName = value;
    } else if (field === 'address') {
      this.placeAddress = value;
    } else if (field === 'description') {
      this.placeDescription = value;
    } else if (field === 'duration') {
      this.placeDuration = value;
    } else if (field === 'cost') {
      this.placeCost = value;
    } else if (field === 'rating') {
      this.placeRating = value;
    } else if (field === 'openingHours') {
      this.placeOpeningHours = value;
    } else if (field === 'phone') {
      this.placePhone = value;
    }
  }

  /**
   * 保存地点：editingPlaceId > 0 表示编辑，否则表示新增。
   */
  async savePlace() {
    if (this.isSavingPlace || this.guideId <= 0 || !this.canEditGuide()) {
      if (!this.canEditGuide()) {
        promptAction.showToast({ message: '先点击修改，复制为我的攻略' });
      }
      return;
    }
    this.isSavingPlace = true;
    try {
      if (this.dbGroups.length === 0) {
        await createPlaceGroup(this.guideId, '默认分组');
        await this.loadData();
      }
      const group = this.dbGroups[this.placeGroupIndex] || this.dbGroups[0];
      if (group === undefined) {
        return;
      }

      if (this.editingPlaceId > 0) {
        await updatePlace({
          id: this.editingPlaceId,
          groupId: group.id,
          name: this.placeName,
          address: this.placeAddress,
          lat: 0,
          lng: 0,
          description: this.placeDescription,
          sortOrder: this.findPlaceSortOrder(this.editingPlaceId),
          category: this.findPlaceCategory(this.editingPlaceId),
          duration: this.placeDuration,
          cost: this.placeCost,
          rating: this.getPlaceRatingValue(),
          openingHours: this.placeOpeningHours,
          phone: this.placePhone,
          imageUri: this.placeImageUri
        });
      } else {
        await createPlace(
          this.guideId,
          group.id,
          this.placeName,
          this.placeAddress,
          this.placeDescription,
          this.placeDuration,
          this.placeCost,
          this.getPlaceRatingValue(),
          this.placeOpeningHours,
          this.placePhone,
          this.placeImageUri
        );
      }
      this.setPlaceDialogVisible(false);
      promptAction.showToast({ message: this.editingPlaceId > 0 ? '地点已更新' : '地点已添加' });
      await this.refreshGuideData();
    } finally {
      this.isSavingPlace = false;
    }
  }

  /**
   * 删除地点。
   */
  async removePlace(placeId: number) {
    await deletePlace(this.guideId, placeId);
    promptAction.showToast({ message: '地点已删除' });
    await this.refreshGuideData();
  }

  // 查找某个地点当前排序值，编辑地点时保持原排序。
  findPlaceSortOrder(placeId: number): number {
    let sortOrder = 0;
    this.placesMap.forEach((places: SimplePlace[]) => {
      const place = places.find((item: SimplePlace) => item.id === placeId);
      if (place !== undefined) {
        sortOrder = place.sortOrder || 0;
      }
    });
    return sortOrder;
  }

  // 查找某个地点当前分类，编辑地点时保持原分类。
  findPlaceCategory(placeId: number): string {
    let category = 'scenic';
    this.placesMap.forEach((places: SimplePlace[]) => {
      const place = places.find((item: SimplePlace) => item.id === placeId);
      if (place !== undefined) {
        category = place.category || 'scenic';
      }
    });
    return category;
  }

  // 把推荐指数输入框内容转换成 0-5 的整数。
  getPlaceRatingValue(): number {
    const value = Number(this.placeRating);
    if (isNaN(value) || value < 0) {
      return 0;
    }
    if (value > 5) {
      return 5;
    }
    return Math.floor(value);
  }

  /**
   * 选择地点图片。
   */
  async selectPlaceImage() {
    const imageUri = await this.pickImageUri();
    if (imageUri.length > 0) {
      this.placeImageUri = imageUri;
      promptAction.showToast({ message: '图片已选择' });
    } else {
      promptAction.showToast({ message: '选择图片失败' });
    }
  }

  /**
   * 选择攻略封面。
   */
  async selectGuideCoverImage() {
    if (this.guideId <= 0 || !this.canEditGuide()) {
      promptAction.showToast({ message: '先点击修改，复制为我的攻略' });
      return;
    }
    const imageUri = await this.pickImageUri();
    if (imageUri.length > 0) {
      this.guideCoverImage = imageUri;
      await updateGuideCoverImage(this.guideId, this.guideCoverImage);
      await this.loadGuideInfo();
      promptAction.showToast({ message: '攻略封面已更新' });
    } else {
      promptAction.showToast({ message: '选择封面失败' });
    }
  }

  // 通用图片选择方法，地点图片和攻略封面都使用它。
  async pickImageUri(): Promise<string> {
    try {
      const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
      photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;
      const photoPicker = new photoAccessHelper.PhotoViewPicker();
      const photoSelectResult = await photoPicker.select(photoSelectOptions);
      return photoSelectResult.photoUris.length > 0 ? photoSelectResult.photoUris[0] : '';
    } catch (e) {
      return '';
    }
  }

  /**
   * 清除攻略封面。
   */
  async clearGuideCoverImage() {
    if (this.guideId <= 0 || !this.canEditGuide()) {
      return;
    }
    this.guideCoverImage = '';
    await updateGuideCoverImage(this.guideId, '');
    await this.loadGuideInfo();
    promptAction.showToast({ message: '攻略封面已清除' });
  }

  // 判断地点是否有可展开的详情字段。
  hasPlaceDetail(place: SimplePlace): boolean {
    return !!place.duration || !!place.cost || !!place.openingHours || !!place.phone || ((place.rating || 0) > 0);
  }

  /**
   * 打开地点分类菜单。
   */
  openCategoryMenu(placeId: number) {
    this.categoryPlaceId = placeId;
    this.setCategoryMenuVisible(true);
  }

  /**
   * 选择地点分类并保存。
   */
  async selectPlaceCategory(category: string) {
    if (this.categoryPlaceId <= 0) {
      return;
    }
    await updatePlaceCategory(this.categoryPlaceId, category);
    this.setCategoryMenuVisible(false);
    promptAction.showToast({ message: '地点类型已更新' });
    await this.refreshGuideData();
  }

  /**
   * 打开攻略名称编辑弹窗。
   */
  openEditGuideNameDialog() {
    this.editGuideName = this.guideName;
    this.setEditGuideNameVisible(true);
  }

  /**
   * 保存攻略名称。
   */
  async saveGuideName() {
    if (this.guideId <= 0) {
      return;
    }
    await updateGuideName(this.guideId, this.editGuideName);
    this.guideName = this.editGuideName.trim().length > 0 ? this.editGuideName.trim() : '新建攻略';
    await this.loadGuideInfo();
    await this.recordCurrentView();
    this.setEditGuideNameVisible(false);
    promptAction.showToast({ message: '攻略名称已更新' });
  }

  /**
   * 关闭名称编辑弹窗。mode 为 group 表示分组，guide 表示攻略。
   */
  closeNameEditDialog(mode: string) {
    if (mode === 'group') {
      this.setEditGroupVisible(false);
    } else {
      this.setEditGuideNameVisible(false);
    }
  }

  /**
   * 保存名称编辑弹窗内容。
   */
  async saveNameEditDialog(mode: string) {
    if (mode === 'guide') {
      await this.saveGuideName();
      return;
    }
    if (this.editGroupName.trim() !== '' && this.editGroupIndex > 0) {
      const group = this.dbGroups[this.editGroupIndex - 1];
      if (group !== undefined) {
        await renamePlaceGroup(group.id, this.editGroupName);
        await this.refreshGuideData();
      }
    }
    this.setEditGroupVisible(false);
  }

  /**
   * 点赞或取消点赞。
   */
  async toggleLike() {
    if (!this.canInteractGuide()) {
      return;
    }
    this.guideLiked = await toggleGuideLike(this.guideId, this.guideSourceType);
    promptAction.showToast({ message: this.guideLiked ? '已点赞' : '已取消点赞' });
  }

  /**
   * 收藏或取消收藏。
   */
  async toggleFavorite() {
    if (!this.canInteractGuide()) {
      return;
    }
    this.guideFavorited = await toggleGuideFavorite(this.guideId, this.guideSourceType);
    promptAction.showToast({ message: this.guideFavorited ? '已收藏' : '已取消收藏' });
  }

  // 是否允许点赞收藏：推荐攻略和未发布/已发布攻略都允许互动。
  canInteractGuide(): boolean {
    return this.guideExists && (this.guideSourceType === 'tip' || this.guideStatus === 0 || this.guideStatus === 1);
  }

  // 是否允许编辑：只有自己的 guide 类型攻略可以编辑。
  canEditGuide(): boolean {
    return this.guideExists && this.guideSourceType === 'guide';
  }

  /**
   * 如果从首页推荐进入，这个方法会把推荐攻略复制成“我的攻略”。
   */
  async convertToOwnGuide() {
    if (this.guideSourceType === 'guide') {
      return;
    }
    const newGuideId = await createGuide(this.guideName, this.guideRegion || '未选择');
    this.guideId = newGuideId;
    this.guideSourceType = 'guide';
    this.guideStatus = 0;
    this.guideExists = true;
    this.shouldSyncGuideInfo = true;
    this.currentGroup = 0;
    await this.refreshGuideData();
    await this.loadGuideInteraction();
    await this.recordCurrentView();
    promptAction.showToast({ message: '已复制为我的攻略' });
  }

  /**
   * 长按地点后开始拖动排序。
   */
  startDrag(placeId: number, index: number) {
    if (this.currentGroup === 0) {
      return;
    }
    this.draggingPlaceId = placeId;
    this.dragStartIndex = index;
    this.dragOffsetY = 0;
    promptAction.showToast({ message: '上下拖动调整顺序' });
  }

  /**
   * 拖动结束后，根据上下偏移计算新位置，并保存排序。
   */
  async finishDrag(offsetY: number) {
    if (this.draggingPlaceId <= 0 || this.dragStartIndex < 0 || this.currentGroup === 0) {
      this.resetDrag();
      return;
    }
    const places = this.getCurrentPlaces();
    const fromIndex = this.dragStartIndex;
    const step = Math.round(offsetY / 86);
    let toIndex = fromIndex + step;
    if (toIndex < 0) {
      toIndex = 0;
    }
    if (toIndex >= places.length) {
      toIndex = places.length - 1;
    }

    if (fromIndex !== toIndex) {
      const ordered = [...places];
      const moving = ordered.splice(fromIndex, 1)[0];
      ordered.splice(toIndex, 0, moving);
      await updatePlacesSortOrder(ordered.map((place: SimplePlace) => place.id));
      promptAction.showToast({ message: '顺序已更新' });
      await this.refreshGuideData();
    }
    this.resetDrag();
  }

  /**
   * 重置拖动状态。
   */
  resetDrag() {
    this.draggingPlaceId = 0;
    this.dragStartIndex = -1;
    this.dragOffsetY = 0;
  }

  // 通用弹窗动画封装。
  animatePopup(action: () => void) {
    animateTo({ duration: 240, curve: Curve.EaseOut }, action);
  }

  /**
   * 以下 setXXXVisible 方法用于控制不同弹窗显示状态。
   */
  setGroupDialogVisible(visible: boolean) {
    this.animatePopup(() => {
      this.showGroupDialog = visible;
    });
  }

  setEditGroupVisible(visible: boolean) {
    this.animatePopup(() => {
      this.showEditGroup = visible;
    });
  }

  setEditGuideNameVisible(visible: boolean) {
    this.animatePopup(() => {
      this.showEditGuideName = visible;
    });
  }

  setPlaceDialogVisible(visible: boolean) {
    this.animatePopup(() => {
      this.showPlaceDialog = visible;
    });
  }

  setCategoryMenuVisible(visible: boolean) {
    this.animatePopup(() => {
      this.showCategoryMenu = visible;
    });
  }

  setStatusConfirmVisible(visible: boolean) {
    this.animatePopup(() => {
      this.showStatusConfirm = visible;
    });
  }

  openStatusConfirm(status: number) {
    this.pendingStatus = status;
    this.setStatusConfirmVisible(true);
  }

  /**
   * 确认保存/发布/删除后执行真正的状态变更。
   */
  async confirmStatusChange() {
    const status = this.pendingStatus;
    this.setStatusConfirmVisible(false);
    await this.changeGuideStatus(status);
  }

  /**
   * 展开或收起地点详情。
   */
  togglePlaceExpanded(placeId: number) {
    this.expandedPlaceId = this.expandedPlaceId === placeId ? 0 : placeId;
  }

  // 根据 pendingStatus 返回确认弹窗标题、说明或按钮文字。
  statusConfirmText(type: string): string {
    const isDelete = this.pendingStatus === 2;
    const isForeverDelete = isDelete && this.guideStatus === 2;
    if (type === 'title') {
      return this.pendingStatus === 1 ? '发布攻略' : isForeverDelete ? '彻底删除攻略' : isDelete ? '删除攻略' : '保存到未发布';
    }
    if (type === 'button') {
      return this.pendingStatus === 1 ? '发布' : isForeverDelete ? '彻底删除' : isDelete ? '删除' : '保存';
    }
    if (this.pendingStatus === 1) {
      return '发布后会出现在个人页已发布列表，其他用户也会以访客视角打开。';
    }
    if (isForeverDelete) {
      return '这份攻略会从本地数据库中真正删除，此操作不可恢复。';
    }
    return isDelete ? '删除后会进入回收站，你仍然可以在个人页回收站中查看。' : '保存后会出现在个人页未发布列表，方便继续编辑。';
  }

  /**
   * 修改攻略状态：保存到未发布、发布、进入回收站或彻底删除。
   */
  async changeGuideStatus(status: number) {
    if (this.guideId <= 0 || !this.canEditGuide()) {
      promptAction.showToast({ message: '先点击修改，复制为我的攻略' });
      return;
    }
    if (status === 2 && this.guideStatus === 2) {
      await deleteGuideForever(this.guideId);
      promptAction.showToast({ message: '攻略已彻底删除' });
      router.replaceUrl({ url: 'pages/person_page', params: { defaultTab: 4 } });
      return;
    }
    await updateGuideStatus(this.guideId, status);
    promptAction.showToast({
      message: status === 1 ? '攻略已发布' : status === 2 ? '攻略已移入回收站' : '攻略已保存到未发布'
    });
    const defaultTab = status === 1 ? 1 : status === 2 ? 4 : 0;
    router.replaceUrl({ url: 'pages/person_page', params: { defaultTab: defaultTab } });
  }

  /**
   * 页面主体：上方地图/封面区域 + 底部可拖动面板 + 各类弹窗。
   */
  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        this.buildTopBar()
        this.buildMapPlaceholder()
      }
      .width('100%').height('100%').backgroundColor(this.bg)

      Column() {
        this.buildGuideActions()
        this.buildGroupPanel()
      }
      .width('100%')
      .height(this.panelExpanded ? '78%' : '58%')
      .animation({ duration: 240, curve: Curve.EaseOut })

      if (this.showGroupDialog) {
        this.buildGroupDialog()
      }
      if (this.showEditGroup) {
        this.buildNameEditDialog('group')
      }
      if (this.showEditGuideName) {
        this.buildNameEditDialog('guide')
      }
      if (this.showPlaceDialog) {
        this.buildPlaceDialog()
      }
      if (this.showCategoryMenu) {
        this.buildCategoryMenu()
      }
      if (this.showStatusConfirm) {
        this.buildStatusConfirmDialog()
      }
    }
    .width('100%').height('100%')
  }

  /**
   * 顶部栏：返回、攻略名称、地区、更新时间、点赞收藏和地点数量。
   */
  @Builder
  buildTopBar() {
    Row() {
      Image($r('app.media.ic_back')).width(22).height(22)
        .margin({ left: 7, right: 7, top: 7, bottom: 7 })
        .onClick(() => {
          router.back();
        })

      Column() {
        Row() {
          Text(this.guideName).fontSize(20).fontWeight(800).fontColor(this.textMain)
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          if (this.canEditGuide()) {
            Image($r('app.media.ic_edit')).width(16).height(16).margin({ left: 6 })
          }
        }
        .width('100%')
        .onClick(() => {
          if (this.canEditGuide()) {
            this.openEditGuideNameDialog();
          }
        })
        if (this.guideRegion) {
          Text(this.guideRegion).fontSize(12).fontColor(this.textSub).margin({ top: 2 })
        }
        if (this.guideUpdatedAt > 0) {
          Text('更新于 ' + this.formatUpdateTime(this.guideUpdatedAt))
            .fontSize(11).fontColor(this.textSub).margin({ top: 2 })
        }
      }.layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 10, right: 8 })

      Row({ space: 8 }) {
        if (this.canInteractGuide()) {
          Column() {
            Image(this.guideLiked ? $r('app.media.ic_like_active') : $r('app.media.ic_like'))
              .width(22).height(22)
          }
          .width(38).height(38).backgroundColor('rgba(255,255,255,0.86)').borderRadius(19)
          .border({ width: 0.5, color: this.dividerColor })
          .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
          .scale({ x: this.guideLiked ? 1.08 : 1, y: this.guideLiked ? 1.08 : 1 })
          .animation({ duration: 180, curve: Curve.EaseOut })
          .onClick(async () => {
            await this.toggleLike();
          })

          Column() {
            Image(this.guideFavorited ? $r('app.media.ic_star_active') : $r('app.media.ic_star'))
              .width(22).height(22)
          }
          .width(38).height(38).backgroundColor('rgba(255,255,255,0.86)').borderRadius(19)
          .border({ width: 0.5, color: this.dividerColor })
          .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
          .scale({ x: this.guideFavorited ? 1.08 : 1, y: this.guideFavorited ? 1.08 : 1 })
          .animation({ duration: 180, curve: Curve.EaseOut })
          .onClick(async () => {
            await this.toggleFavorite();
          })
        }

        Text(this.getTotalPlaces() + '个地点').fontSize(12).fontColor(this.textMain)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor('rgba(255,255,255,0.86)').borderRadius(16)
          .border({ width: 0.5, color: this.dividerColor })
      }
      .alignItems(VerticalAlign.Center)
    }
    .width('100%').height(64).padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center).backgroundColor('rgba(255,255,255,0.92)')
  }

  /**
   * 上方地图/封面区域，当前用封面图片或地图占位展示。
   */
  @Builder
  buildMapPlaceholder() {
    Stack() {
      if (this.guideCoverImage.length > 0) {
        Image(this.guideCoverImage).width('100%').height('100%').objectFit(ImageFit.Cover)
        Column().width('100%').height('100%').backgroundColor('rgba(0,0,0,0.20)')
      } else {
        Column().width('100%').height('100%').backgroundColor('#ECECEC')
        Column() {
          Image($r('app.media.ic_map')).width(42).height(42)
          Text('地图区域').fontSize(17).fontWeight(700).fontColor(this.textMain).margin({ top: 12 })
          Text('可在这里接入高德或百度地图 SDK').fontSize(13).fontColor(this.textSub).margin({ top: 6 })
        }
        .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
      }

      if (this.canEditGuide()) {
        Row({ space: 8 }) {
          Button(this.guideCoverImage.length > 0 ? '更换封面' : '设置封面')
            .height(36).backgroundColor('#FFFFFF').borderRadius(18)
            .fontSize(13).fontColor(this.textMain).fontWeight(FontWeight.Medium)
            .border({ width: 0.6, color: this.dividerColor })
            .onClick(async () => {
              await this.selectGuideCoverImage();
            })
          if (this.guideCoverImage.length > 0) {
            Button('清除')
              .height(36).backgroundColor('rgba(0,0,0,0.72)').borderRadius(18)
              .fontSize(13).fontColor('#FFFFFF').fontWeight(FontWeight.Medium)
              .onClick(async () => {
                await this.clearGuideCoverImage();
              })
          }
        }
        .position({ x: 16, y: 82 })
      }
    }
    .width('100%').layoutWeight(1)
  }

  /**
   * 保存、发布、删除等攻略操作按钮。
   */
  @Builder
  buildGuideActions() {
    Column() {
      if (this.canEditGuide()) {
        Row({ space: 8 }) {
          Button('保存')
            .layoutWeight(1).height(42).backgroundColor(this.surface).borderRadius(21)
            .fontSize(14).fontColor(this.textMain).fontWeight(FontWeight.Medium)
            .border({ width: 0.8, color: this.dividerColor })
            .onClick(() => {
              this.openStatusConfirm(0);
            })

          Button('发布')
            .layoutWeight(1).height(42).backgroundColor(this.primary).borderRadius(21)
            .fontSize(14).fontColor('#FFFFFF').fontWeight(FontWeight.Medium)
            .onClick(() => {
              this.openStatusConfirm(1);
            })

          Button(this.guideStatus === 2 ? '彻底删除' : '删除')
            .layoutWeight(1).height(42).backgroundColor('#FFF4F4').borderRadius(21)
            .fontSize(14).fontColor(this.danger).fontWeight(FontWeight.Medium)
            .border({ width: 0.8, color: '#F0D4D4' })
            .onClick(() => {
              this.openStatusConfirm(2);
            })
        }.width('100%')
      } else {
        Button('修改')
          .width('100%').height(42).backgroundColor(this.primary).borderRadius(21)
          .fontSize(14).fontColor('#FFFFFF').fontWeight(FontWeight.Medium)
          .onClick(async () => {
            await this.convertToOwnGuide();
          })
      }
    }
    .width('100%').padding({ left: 16, right: 16, top: 10, bottom: 10 })
    .backgroundColor('rgba(246,246,246,0.92)')
  }

  /**
   * 底部面板：包含拖拽条、分组 Tab、总览或地点列表。
   */
  @Builder
  buildGroupPanel() {
    Column() {
      Column()
        .width(54).height(5).backgroundColor('#D8D8D8').borderRadius(3)
        .margin({ top: 10, bottom: 12 })
        .onClick(() => {
          this.panelExpanded = !this.panelExpanded;
        })
        .gesture(
          PanGesture({ direction: PanDirection.Vertical, distance: 4 })
            .onActionEnd((event: GestureEvent) => {
              this.panelExpanded = event.offsetY < 0;
            })
        )

      Row() {
        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.groupNames, (name: string, i: number) => {
              Text(name).fontSize(15)
                .fontWeight(i === this.currentGroup ? FontWeight.Bold : FontWeight.Normal)
                .fontColor(i === this.currentGroup ? '#FFFFFF' : this.textMain)
                .padding({ left: 22, right: 22, top: 10, bottom: 10 })
                .backgroundColor(i === this.currentGroup ? this.primary : this.mutedBg)
                .borderRadius(22)
                .animation({ duration: 180, curve: Curve.EaseOut })
                .onClick(() => {
                  this.currentGroup = i;
                })
            })
          }.padding({ left: 16, right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).layoutWeight(1)

        if (this.canEditGuide()) {
          Image($r('app.media.ic_plus')).width(24).height(24)
            .margin({ left: 7, right: 7, top: 7, bottom: 7 })
            .onClick(() => {
              this.addGroup();
            })

          Image($r('app.media.ic_group_grid')).width(24).height(24)
            .margin({ left: 6, right: 12, top: 6, bottom: 6 })
            .onClick(() => {
              this.setGroupDialogVisible(true);
            })
        }
      }
      .width('100%').alignItems(VerticalAlign.Center).margin({ bottom: 12 })

      if (this.currentGroup === 0) {
        this.buildOverview()
      } else {
        this.buildPlaceList()
      }
    }
    .width('100%').height('100%').backgroundColor(this.surface)
    .borderRadius({ topLeft: 24, topRight: 24 })
    .shadow({ radius: 16, color: 'rgba(0,0,0,0.10)', offsetY: -4 })
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 总览页：按分组展示所有地点路线。
   */
  @Builder
  buildOverview() {
    List({ space: 16 }) {
      if (this.dbGroups.length === 0) {
        ListItem() {
          this.buildEmptyPlaces('还没有分组', '新增一个分组后，就可以开始整理地点。', 0)
        }
      } else {
        ForEach(this.dbGroups, (group: SimpleGroup, groupIndex: number) => {
          ListItem() {
            Column() {
              Row() {
                Text(group.name).fontSize(22).fontWeight(800).fontColor(this.textMain).layoutWeight(1)
                Text('›').fontSize(28).fontColor('#C8C8C8')
              }.width('100%').alignItems(VerticalAlign.Center).margin({ bottom: 18 })

              if (this.getGroupPlaces(group).length > 0) {
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(this.getGroupPlaces(group), (place: SimplePlace, i: number) => {
                    Row() {
                      Text((i + 1).toString()).fontSize(12).fontColor('#FFFFFF').fontWeight(700)
                        .width(24).height(24).textAlign(TextAlign.Center)
                        .backgroundColor(this.primary).borderRadius(12)
                      Text(place.name).fontSize(15).fontWeight(600).fontColor(this.textSub)
                        .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ left: 8 })
                      if (i < this.getGroupPlaces(group).length - 1) {
                        Text('→').fontSize(17).fontColor('#D0D0D0').margin({ left: 14, right: 14 })
                      }
                    }
                    .height(34).margin({ right: 4, bottom: 12 }).alignItems(VerticalAlign.Center)
                    .onClick(() => {
                      this.currentGroup = groupIndex + 1;
                    })
                  })
                }.width('100%')
              } else {
                if (this.canEditGuide()) {
                  Button('+ 添加地点')
                    .height(38).backgroundColor(this.mutedBg).borderRadius(19)
                    .fontSize(14).fontColor(this.accentBlue).fontWeight(FontWeight.Medium)
                    .onClick(() => {
                      this.openCreatePlaceDialog(groupIndex);
                    })
                }
              }
            }
            .width('100%').padding({ left: 26, right: 26, top: 26, bottom: 26 })
            .backgroundColor(this.cardBg).borderRadius(22)
            .border({ width: 0.6, color: this.dividerColor })
          }
        })
      }
    }
    .width('100%').layoutWeight(1)
    .padding({ left: 16, right: 16, bottom: 18 })
    .scrollBar(BarState.Off)
  }

  /**
   * 某个分组下的地点列表。
   */
  @Builder
  buildPlaceList() {
    Column() {
      Row() {
        Column() {
          Text(this.groupNames[this.currentGroup] || '分组').fontSize(18).fontWeight(800).fontColor(this.textMain)
          Text('长按地点后拖动，可调整顺序').fontSize(12).fontColor(this.textSub).margin({ top: 4 })
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        if (this.canEditGuide()) {
          Row() {
            Image($r('app.media.ic_plus_white')).width(16).height(16).margin({ right: 6 })
            Text('新增地点').fontSize(13).fontColor('#FFFFFF').fontWeight(FontWeight.Medium)
          }
          .height(36).padding({ left: 14, right: 16 }).backgroundColor(this.primary).borderRadius(18)
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            this.openCreatePlaceDialog();
          })
        }
      }
      .width('100%').padding({ left: 16, right: 16 }).margin({ bottom: 12 })
      .alignItems(VerticalAlign.Center)

      List({ space: 12 }) {
        if (this.getCurrentPlaces().length === 0) {
          ListItem() {
            this.buildEmptyPlaces('还没有地点', '添加第一个地点，开始整理这份攻略。', this.currentGroup - 1)
          }
        } else {
          ForEach(this.getCurrentPlaces(), (place: SimplePlace, i: number) => {
            ListItem() {
              this.buildPlaceCard(place, i)
            }
          })
        }
      }
      .width('100%').layoutWeight(1).padding({ left: 16, right: 16, bottom: 16 })
      .scrollBar(BarState.Off)
    }
    .width('100%').layoutWeight(1)
  }

  /**
   * 空状态：没有分组或没有地点时显示。
   */
  @Builder
  buildEmptyPlaces(title: string, desc: string, groupIndex: number) {
    Column() {
      Image($r('app.media.ic_place')).width(36).height(36)
      Text(title).fontSize(15).fontWeight(FontWeight.Medium).fontColor(this.textMain).margin({ top: 12 })
      Text(desc).fontSize(12).fontColor(this.textSub).margin({ top: 6 }).textAlign(TextAlign.Center)
      if (this.canEditGuide()) {
        Button('新增地点').width(120).height(38).backgroundColor(this.primary).borderRadius(19)
          .fontSize(14).fontColor('#FFFFFF').margin({ top: 18 })
          .onClick(() => {
            this.openCreatePlaceDialog(groupIndex);
          })
      }
    }
    .width('100%').padding({ top: 40, bottom: 40 }).backgroundColor(this.cardBg).borderRadius(18)
    .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
    .border({ width: 0.6, color: this.dividerColor })
  }

  /**
   * 单个地点卡片：显示图片/分类、名称、地址、详情和编辑按钮。
   */
  @Builder
  buildPlaceCard(place: SimplePlace, index: number) {
    Column() {
      Row() {
        Column() {
          if (place.imageUri && place.imageUri.length > 0) {
            Image(place.imageUri).width(72).height(72).objectFit(ImageFit.Cover).borderRadius(16)
          } else {
            this.buildCategoryIcon(place.category || 'scenic')
          }
        }
        .width(72).height(72).backgroundColor(this.mutedBg).borderRadius(16)
        .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
        .margin({ right: 14 })
        .onClick(() => {
          if (this.canEditGuide()) {
            this.openCategoryMenu(place.id);
          }
        })

        Column() {
          Row() {
            Text((index + 1).toString()).fontSize(12).fontColor('#FFFFFF').fontWeight(700)
              .width(22).height(22).textAlign(TextAlign.Center)
              .backgroundColor(this.primary).borderRadius(11).margin({ right: 8 })
            Text(place.name).fontSize(17).fontWeight(700)
              .fontColor(this.textMain).layoutWeight(1).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
          }.width('100%').alignItems(VerticalAlign.Center)

          Row() {
            Text(this.categoryLabel(place.category || 'scenic')).fontSize(11).fontColor(this.textMain)
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .backgroundColor(this.mutedBg).borderRadius(10)
            if ((place.rating || 0) > 0) {
              Text('推荐 ' + place.rating + '/5').fontSize(11).fontColor('#FFFFFF')
                .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                .backgroundColor(this.primary).borderRadius(10).margin({ left: 6 })
            }
          }.width('100%').margin({ top: 7 })

          Text(place.address).fontSize(13).fontColor(this.textSub).margin({ top: 7 })
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
      }.width('100%').alignItems(VerticalAlign.Top)

      if (place.description) {
        Text(place.description).fontSize(13).fontColor(this.textSub).lineHeight(19)
          .margin({ top: 12 }).maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
      }

      if (this.hasPlaceDetail(place)) {
        Flex({ wrap: FlexWrap.Wrap }) {
          if (place.duration) {
            this.placeInfoChip('时长', place.duration)
          }
          if (place.cost) {
            this.placeInfoChip('费用', place.cost)
          }
          if (place.openingHours) {
            this.placeInfoChip('开放', place.openingHours)
          }
          if (place.phone) {
            this.placeInfoChip('电话', place.phone)
          }
        }.width('100%').margin({ top: 12 })
      }

      if (this.expandedPlaceId === place.id) {
        Column() {
          Column().width('100%').height(1).backgroundColor(this.dividerColor).margin({ bottom: 14 })
          this.placeDetailRow('完整地址', place.address)
          if (place.description) {
            this.placeDetailRow('地点说明', place.description)
          }
          if (place.duration) {
            this.placeDetailRow('游玩时长', place.duration)
          }
          if (place.cost) {
            this.placeDetailRow('参考费用', place.cost)
          }
          if ((place.rating || 0) > 0) {
            this.placeDetailRow('推荐指数', (place.rating || 0).toString() + '/5')
          }
          if (place.openingHours) {
            this.placeDetailRow('开放时间', place.openingHours)
          }
          if (place.phone) {
            this.placeDetailRow('联系电话', place.phone)
          }
          if (place.imageUri && place.imageUri.length > 0) {
            Image(place.imageUri).width('100%').height(150).objectFit(ImageFit.Cover).borderRadius(14)
              .margin({ top: 8 })
          }
          Text('点击卡片收起').fontSize(11).fontColor(this.textSub).margin({ top: 12 })
        }
        .width('100%')
        .padding({ top: 14 })
        .animation({ duration: 180, curve: Curve.EaseOut })
      }

      if (this.canEditGuide()) {
        Row() {
          Text('长按拖动排序').fontSize(11).fontColor(this.textSub).layoutWeight(1)
          Image($r('app.media.ic_edit')).width(20).height(20).margin({ right: 16 })
            .onClick(() => {
              this.openEditPlaceDialog(place);
            })
          Image($r('app.media.ic_minus')).width(20).height(20)
            .onClick(() => {
              this.removePlace(place.id);
            })
        }.width('100%').margin({ top: 12 }).alignItems(VerticalAlign.Center)
      }
    }
    .width('100%').padding(16).backgroundColor(this.cardBg).borderRadius(18)
    .border({ width: 0.6, color: this.draggingPlaceId === place.id ? this.primary : this.dividerColor })
    .shadow(this.draggingPlaceId === place.id ? { radius: 14, color: 'rgba(0,0,0,0.18)', offsetY: 8 } : { radius: 0 })
    .scale({ x: this.draggingPlaceId === place.id ? 1.03 : 1, y: this.draggingPlaceId === place.id ? 1.03 : 1 })
    .translate({ y: this.draggingPlaceId === place.id ? this.dragOffsetY : 0 })
    .animation({ duration: 160, curve: Curve.EaseOut })
    .onClick(() => {
      this.togglePlaceExpanded(place.id);
    })
    .gesture(
      GestureGroup(GestureMode.Sequence,
        LongPressGesture({ duration: 420 })
          .onAction(() => {
            this.startDrag(place.id, index);
          }),
        PanGesture({ direction: PanDirection.Vertical, distance: 1 })
          .onActionUpdate((event: GestureEvent) => {
            if (this.draggingPlaceId === place.id) {
              this.dragOffsetY = event.offsetY;
            }
          })
          .onActionEnd(async (event: GestureEvent) => {
            await this.finishDrag(event.offsetY);
          })
      )
    )
  }

  /**
   * 地点展开后的详情行。
   */
  @Builder
  placeDetailRow(label: string, value: string) {
    Row() {
      Text(label).fontSize(12).fontColor(this.textSub).width(70)
      Text(value).fontSize(13).fontColor(this.textMain).lineHeight(20)
        .layoutWeight(1)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .margin({ bottom: 10 })
  }

  /**
   * 地点详情标签，例如时长、费用、开放时间。
   */
  @Builder
  placeInfoChip(label: string, value: string) {
    Row() {
      Text(label).fontSize(10).fontColor(this.textSub).margin({ right: 4 })
      Text(value).fontSize(11).fontColor(this.textMain).fontWeight(FontWeight.Medium)
        .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .height(26)
    .padding({ left: 9, right: 9 })
    .backgroundColor(this.mutedBg)
    .borderRadius(13)
    .margin({ right: 6, bottom: 6 })
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 根据地点分类显示对应 SVG 图标。
   */
  @Builder
  buildCategoryIcon(category: string) {
    if (category === 'food') {
      Image($r('app.media.ic_category_food')).width(28).height(28)
    } else if (category === 'hotel') {
      Image($r('app.media.ic_category_hotel')).width(28).height(28)
    } else if (category === 'fun') {
      Image($r('app.media.ic_category_fun')).width(28).height(28)
    } else if (category === 'other') {
      Image($r('app.media.ic_category_other')).width(28).height(28)
    } else {
      Image($r('app.media.ic_category_scenic')).width(28).height(28)
    }
  }

  // 把分类英文值转换成中文显示。
  categoryLabel(category: string): string {
    if (category === 'food') {
      return '美食';
    }
    if (category === 'hotel') {
      return '住宿';
    }
    if (category === 'fun') {
      return '娱乐';
    }
    if (category === 'other') {
      return '其他';
    }
    return '景点';
  }

  /**
   * 分组管理弹窗，可以新增、删除、重命名和调整分组。
   */
  @Builder
  buildGroupDialog() {
    Stack() {
      Column().width('100%').height('100%').backgroundColor('rgba(0,0,0,0.42)')
        .onClick(() => {
          this.setGroupDialogVisible(false);
        })

      Column() {
        Row() {
          Column() {
            Text('分组列表').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.textMain)
            Text('管理分组名称和顺序').fontSize(13).fontColor(this.textSub).margin({ top: 4 })
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          Image($r('app.media.ic_close')).width(18).height(18)
            .margin({ left: 9, right: 9, top: 9, bottom: 9 })
            .onClick(() => {
              this.setGroupDialogVisible(false);
            })
        }.width('100%').padding({ left: 24, right: 24, top: 24, bottom: 16 })

        Scroll() {
          Column({ space: 12 }) {
            ForEach(this.groupNames, (name: string, i: number) => {
              Row() {
                if (i > 0) {
                  Column() {
                    Image($r('app.media.ic_minus')).width(18).height(18)
                  }.width(28).height(28).backgroundColor('#FFF4F4').borderRadius(14)
                    .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
                    .margin({ right: 12 })
                    .onClick(() => {
                      this.removeGroup(i);
                    })
                } else {
                  Column().width(28).margin({ right: 12 })
                }

                Text(name).fontSize(16)
                  .fontColor(i === 0 ? this.textSub : this.textMain)
                  .fontWeight(i === 0 ? FontWeight.Normal : FontWeight.Medium)
                  .layoutWeight(1)

                if (i > 0) {
                  Image($r('app.media.ic_edit')).width(20).height(20).margin({ right: 12 })
                    .onClick(() => {
                      this.editGroupIndex = i;
                      this.editGroupName = name;
                      this.setEditGroupVisible(true);
                    })

                  Column({ space: 4 }) {
                    Image(i > 1 ? $r('app.media.ic_chevron_up') : $r('app.media.ic_chevron_up_disabled')).width(16).height(16)
                      .onClick(() => {
                        this.moveGroup(i, -1);
                      })
                    Image(i < this.groupNames.length - 1 ? $r('app.media.ic_chevron_down') : $r('app.media.ic_chevron_down_disabled')).width(16).height(16)
                      .onClick(() => {
                        this.moveGroup(i, 1);
                      })
                  }.width(24).height(36).justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
                }
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .backgroundColor(this.surface).borderRadius(14)
              .border({ width: 0.6, color: this.dividerColor })
            })
          }.width('100%')
        }
        .scrollBar(BarState.Off).layoutWeight(1).padding({ left: 24, right: 24 })

        Button('+ 新增分组').width(180).height(50).backgroundColor(this.primary)
          .borderRadius(25).fontSize(16).fontColor('#FFFFFF').fontWeight(FontWeight.Medium)
          .margin({ top: 20, bottom: 20 })
          .onClick(() => {
            this.addGroup();
          })
      }
      .width('100%').height('70%').backgroundColor(this.surface)
      .borderRadius({ topLeft: 24, topRight: 24 }).alignItems(HorizontalAlign.Start)
    }
    .width('100%').height('100%').alignContent(Alignment.Bottom).zIndex(200)
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 40 })))
  }

  /**
   * 通用名称编辑弹窗：修改分组名称或攻略名称。
   */
  @Builder
  buildNameEditDialog(mode: string) {
    Stack() {
      Column().width('100%').height('100%').backgroundColor('rgba(0,0,0,0.42)')
        .onClick(() => {
          this.closeNameEditDialog(mode);
        })

      Column() {
        Text(mode === 'group' ? '修改分组名称' : '修改攻略名称')
          .fontSize(18).fontWeight(FontWeight.Bold).fontColor(this.textMain).margin({ bottom: 20 })

        TextInput({
          placeholder: mode === 'group' ? '请输入分组名称' : '请输入攻略名称',
          text: mode === 'group' ? this.editGroupName : this.editGuideName
        })
          .width('100%').height(48).backgroundColor(this.bg).borderRadius(12)
          .border({ width: 0.5, color: this.dividerColor })
          .padding({ left: 16, right: 16 }).fontSize(16)
          .onChange((value: string) => {
            if (mode === 'group') {
              this.editGroupName = value;
            } else {
              this.editGuideName = value;
            }
          })
          .margin({ bottom: 24 })

        Row({ space: 12 }) {
          Button('取消').layoutWeight(1).height(44).backgroundColor(this.mutedBg)
            .borderRadius(22).fontSize(16).fontColor(this.textMain)
            .onClick(() => {
              this.closeNameEditDialog(mode);
            })
          Button('确定').layoutWeight(1).height(44).backgroundColor(this.primary)
            .borderRadius(22).fontSize(16).fontColor('#FFFFFF')
            .onClick(async () => {
              await this.saveNameEditDialog(mode);
            })
        }.width('100%')
      }
      .width('85%').padding(24).backgroundColor(this.surface).borderRadius(20)
    }
    .width('100%').height('100%').alignContent(Alignment.Center).zIndex(mode === 'group' ? 300 : 320)
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 18 })))
  }

  /**
   * 保存/发布/删除确认弹窗，防止误操作。
   */
  @Builder
  buildStatusConfirmDialog() {
    Stack() {
      Column().width('100%').height('100%').backgroundColor('rgba(0,0,0,0.46)')
        .onClick(() => {
          this.setStatusConfirmVisible(false);
        })

      Column() {
        Text(this.statusConfirmText('title')).fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.textMain)
          .width('100%').textAlign(TextAlign.Start)
        Text(this.statusConfirmText('desc')).fontSize(14).fontColor(this.textSub).lineHeight(21)
          .width('100%').margin({ top: 10, bottom: 24 })

        Row({ space: 12 }) {
          Button('取消').layoutWeight(1).height(44).backgroundColor(this.mutedBg)
            .borderRadius(22).fontSize(15).fontColor(this.textMain)
            .onClick(() => {
              this.setStatusConfirmVisible(false);
            })
          Button(this.statusConfirmText('button')).layoutWeight(1).height(44)
            .backgroundColor(this.pendingStatus === 2 ? this.danger : this.primary)
            .borderRadius(22).fontSize(15).fontColor('#FFFFFF').fontWeight(FontWeight.Medium)
            .onClick(async () => {
              await this.confirmStatusChange();
            })
        }.width('100%')
      }
      .width('84%')
      .padding({ left: 24, right: 24, top: 26, bottom: 22 })
      .backgroundColor(this.surface)
      .borderRadius(22)
      .shadow({ radius: 24, color: 'rgba(0,0,0,0.18)', offsetY: 8 })
    }
    .width('100%').height('100%').alignContent(Alignment.Center).zIndex(430)
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 18 })))
  }

  /**
   * 地点分类选择浮层。
   */
  @Builder
  buildCategoryMenu() {
    Stack() {
      Column().width('100%').height('100%').backgroundColor('rgba(0,0,0,0.20)')
        .onClick(() => {
          this.setCategoryMenuVisible(false);
        })

      Column() {
        Row({ space: 18 }) {
          this.categoryItem('scenic', '景点')
          this.categoryItem('food', '美食')
          this.categoryItem('hotel', '住宿')
          this.categoryItem('fun', '娱乐')
          this.categoryItem('other', '其他')
        }
        .height(72).padding({ left: 18, right: 18 })
        .justifyContent(FlexAlign.SpaceAround).alignItems(VerticalAlign.Center)
      }
      .width('92%').height(86).backgroundColor('rgba(255,255,255,0.98)')
      .borderRadius(28).shadow({ radius: 16, color: 'rgba(0,0,0,0.18)', offsetY: 6 })
      .position({ x: '4%', y: '66%' })
    }
    .width('100%').height('100%').zIndex(360)
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 16 })))
  }

  /**
   * 分类菜单中的单个分类按钮。
   */
  @Builder
  categoryItem(category: string, label: string) {
    Column() {
      this.buildCategoryIcon(category)
      Text(label).fontSize(12).fontColor(this.textMain).fontWeight(FontWeight.Medium).margin({ top: 6 })
    }
    .width(48).height(58).justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
    .onClick(async () => {
      await this.selectPlaceCategory(category);
    })
  }

  /**
   * 地点图片选择区域。
   */
  @Builder
  buildPlaceImagePicker() {
    Column() {
      Text('地点图片').fontSize(13).fontColor(this.textSub).width('100%').margin({ bottom: 8 })
      Row() {
        Column() {
          if (this.placeImageUri.length > 0) {
            Image(this.placeImageUri).width(64).height(64).objectFit(ImageFit.Cover).borderRadius(14)
          } else {
            Image($r('app.media.ic_plus')).width(24).height(24)
          }
        }
        .width(64).height(64).backgroundColor(this.bg).borderRadius(14)
        .border({ width: 0.5, color: this.dividerColor })
        .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
        .margin({ right: 12 })
        .onClick(async () => {
          await this.selectPlaceImage();
        })

        Column() {
          Text(this.placeImageUri.length > 0 ? '已选择地点图片' : '选择一张地点图片')
            .fontSize(14).fontWeight(FontWeight.Medium).fontColor(this.textMain)
          Text('保存地点后会写入本地数据库')
            .fontSize(12).fontColor(this.textSub).margin({ top: 4 })
        }.layoutWeight(1).alignItems(HorizontalAlign.Start)

        if (this.placeImageUri.length > 0) {
          Button('清除').width(64).height(34).backgroundColor(this.mutedBg)
            .borderRadius(17).fontSize(13).fontColor(this.textMain)
            .onClick(() => {
              this.placeImageUri = '';
            })
        }
      }.width('100%').alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .margin({ bottom: 16 })
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 地点表单中的整行输入框。
   */
  @Builder
  placeTextInput(label: string, placeholder: string, text: string, field: string, bottom: number = 16) {
    Column() {
      Text(label).fontSize(13).fontColor(this.textSub).width('100%').margin({ bottom: 8 })
      TextInput({ placeholder: placeholder, text: text })
        .width('100%')
        .height(46)
        .backgroundColor(this.bg)
        .borderRadius(12)
        .border({ width: 0.5, color: this.dividerColor })
        .padding({ left: 14, right: 14 })
        .fontSize(15)
        .onChange((value: string) => {
          this.updatePlaceFormField(field, value);
        })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: bottom })
  }

  /**
   * 地点表单中的半行输入框，用于时长、费用等并排字段。
   */
  @Builder
  placeCompactTextInput(label: string, placeholder: string, text: string, field: string) {
    Column() {
      Text(label).fontSize(13).fontColor(this.textSub).width('100%').margin({ bottom: 8 })
      TextInput({ placeholder: placeholder, text: text })
        .width('100%')
        .height(44)
        .backgroundColor(this.bg)
        .borderRadius(12)
        .border({ width: 0.5, color: this.dividerColor })
        .padding({ left: 12, right: 12 })
        .fontSize(14)
        .onChange((value: string) => {
          this.updatePlaceFormField(field, value);
        })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 地点所属分组选择器。
   */
  @Builder
  buildPlaceGroupSelector() {
    Column() {
      Text('所属分组').fontSize(13).fontColor(this.textSub).width('100%').margin({ bottom: 10 })
      if (this.dbGroups.length > 0) {
        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.dbGroups, (group: SimpleGroup, index: number) => {
              Text(group.name).fontSize(13)
                .fontWeight(this.placeGroupIndex === index ? FontWeight.Medium : FontWeight.Normal)
                .fontColor(this.placeGroupIndex === index ? '#FFFFFF' : this.textMain)
                .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                .backgroundColor(this.placeGroupIndex === index ? this.primary : this.mutedBg)
                .borderRadius(16)
                .onClick(() => {
                  this.placeGroupIndex = index;
                })
            })
          }
        }
        .scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%')
      } else {
        Text('保存时会自动创建默认分组').fontSize(13).fontColor(this.textSub).width('100%')
      }
    }
    .width('100%').alignItems(HorizontalAlign.Start).margin({ bottom: 18 })
  }

  /**
   * 地点弹窗底部取消/保存按钮。
   */
  @Builder
  buildPlaceDialogActions() {
    Row({ space: 12 }) {
      Button('取消').layoutWeight(1).height(44).backgroundColor(this.mutedBg)
        .borderRadius(22).fontSize(16).fontColor(this.textMain)
        .onClick(() => {
          this.setPlaceDialogVisible(false);
        })
      Button(this.isSavingPlace ? '保存中...' : '保存').layoutWeight(1).height(44).backgroundColor(this.primary)
        .borderRadius(22).fontSize(16).fontColor('#FFFFFF')
        .enabled(!this.isSavingPlace)
        .onClick(async () => {
          await this.savePlace();
        })
    }.width('100%')
  }

  /**
   * 新增/编辑地点弹窗。
   */
  @Builder
  buildPlaceDialog() {
    Stack() {
      Column().width('100%').height('100%').backgroundColor('rgba(0,0,0,0.42)')
        .onClick(() => {
          this.setPlaceDialogVisible(false);
        })

      Column() {
        Row() {
          Text(this.editingPlaceId > 0 ? '编辑地点' : '新增地点')
            .fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.textMain).layoutWeight(1)
          Image($r('app.media.ic_close')).width(18).height(18)
            .margin({ left: 9, right: 9, top: 9, bottom: 9 })
            .onClick(() => {
              this.setPlaceDialogVisible(false);
            })
        }.width('100%').margin({ bottom: 20 }).alignItems(VerticalAlign.Center)

        Scroll() {
          Column() {
            this.buildPlaceGroupSelector()
            this.buildPlaceImagePicker()
            this.placeTextInput('地点名称', '例如：故宫博物院', this.placeName, 'name')
            this.placeTextInput('地址', '例如：东城区景山前街4号', this.placeAddress, 'address')
            this.placeTextInput('备注', '写一点游玩提示或亮点', this.placeDescription, 'description')
            Row({ space: 10 }) {
              this.placeCompactTextInput('游玩时长', '例如：2小时', this.placeDuration, 'duration')
              this.placeCompactTextInput('费用', '例如：¥80', this.placeCost, 'cost')
            }.width('100%').margin({ bottom: 16 })
            Row({ space: 10 }) {
              this.placeCompactTextInput('推荐指数', '0-5', this.placeRating, 'rating')
              this.placeCompactTextInput('开放时间', '例如：9:00-18:00', this.placeOpeningHours, 'openingHours')
            }.width('100%').margin({ bottom: 16 })
            this.placeTextInput('联系电话', '例如：010-12345678', this.placePhone, 'phone', 24)
            this.buildPlaceDialogActions()
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding({ bottom: 4 })
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
      }
      .width('88%').height('86%').padding(24).backgroundColor(this.surface).borderRadius(20)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%').height('100%').alignContent(Alignment.Center).zIndex(400)
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 18 })))
  }
}
