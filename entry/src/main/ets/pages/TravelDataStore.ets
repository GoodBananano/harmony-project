/**
 * 本地数据库数据层
 * 集中管理关系型数据库建表、默认数据和增删改查方法。
 */
import { common } from '@kit.AbilityKit';
import { relationalStore } from '@kit.ArkData';

/**
 * 数据层文件：集中管理本地数据库的表结构、默认数据和增删改查方法。
 * 页面文件只调用这里导出的方法，不直接写 SQL，这样代码更清楚。
 * 地点数据结构：一个地点属于某个攻略和分组，可以保存分类、图片和详情字段。
 */
export interface SimplePlace {
  id: number;
  guideId?: number;
  groupId?: number;
  name: string;
  address: string;
  lat: number;
  lng: number;
  description?: string;
  createdAt?: number;
  updatedAt?: number;
  sortOrder?: number;
  category?: string;
  duration?: string;
  cost?: string;
  rating?: number;
  openingHours?: string;
  phone?: string;
  imageUri?: string;
}

/**
 * 分组数据结构：一个攻略可以有多个分组，每个分组下有多个地点。
 */
export interface SimpleGroup {
  id: number;
  guideId?: number;
  name: string;
  sortOrder?: number;
  places?: SimplePlace[];
}

/**
 * 攻略数据结构：status 表示攻略状态，0 未发布，1 已发布，2 回收站。
 */
export interface SimpleGuide {
  id: number;
  name: string;
  region: string;
  places: number;
  status: number; // 0 = draft, 1 = published
  coCreators?: number;
  createdAt?: number;
  updatedAt?: number;
  sourceType?: string;
  coverImage?: string;
}

/**
 * 首页推荐攻略数据结构：tips 表用来模拟平台推荐内容。
 */
export interface SimpleTip {
  id: number;
  title: string;
  region: string;
  author: string;
  time?: string;
  coCreators?: number;
}

/**
 * 用户资料结构：用于个人页展示和资料编辑页保存。
 */
export interface UserProfile {
  nickname: string;
  bio: string;
  avatar?: string;
  updatedAt?: number;
}

/**
 * 最近浏览记录结构：首页“最近浏览”多条历史记录使用。
 */
export interface RecentViewRecord {
  guideId: number;
  itemType: string;
  title: string;
  region: string;
  places: number;
  viewedAt: number;
}

/**
 * 数据库配置：name 是数据库文件名，S1 表示普通安全等级。
 */
const STORE_CONFIG: relationalStore.StoreConfig = {
  name: 'travel_guide.db',
  securityLevel: relationalStore.SecurityLevel.S1
};

/**
 * rdbStore 保存数据库连接；databaseReady 防止重复初始化数据库。
 */
let rdbStore: relationalStore.RdbStore | undefined = undefined;
let databaseReady: boolean = false;

/**
 * 默认攻略数据：首次安装应用时写入，避免首页和个人页没有内容。
 */
const defaultGuides: SimpleGuide[] = [
  { id: 1, name: '东城区漫步', region: '北京', places: 5, status: 0, createdAt: Date.now() - 3600000 },
  { id: 2, name: '五日深度游', region: '北京', places: 12, status: 1, createdAt: Date.now() - 7200000 },
  { id: 3, name: '美食之旅', region: '成都', places: 8, status: 0, createdAt: Date.now() - 10800000 },
  { id: 4, name: '西湖一日游', region: '杭州', places: 6, status: 1, createdAt: Date.now() - 14400000 },
  { id: 5, name: '夫子庙夜游', region: '南京', places: 4, status: 1, createdAt: Date.now() - 18000000 },
  { id: 6, name: '青岛海滨游', region: '青岛', places: 7, status: 0, createdAt: Date.now() - 21600000 },
  { id: 7, name: '上海夜景', region: '上海', places: 9, status: 0, createdAt: Date.now() - 25200000 },
  { id: 8, name: '南京古都行', region: '南京', places: 6, status: 1, createdAt: Date.now() - 28800000 },
];

/**
 * 默认推荐数据：用于首页推荐瀑布流展示。
 */
const defaultTips: SimpleTip[] = [
  { id: 1, title: '青岛海边轻旅行', region: '青岛', author: '超级大王', time: '1小时前', coCreators: 2 },
  { id: 2, title: '北京胡同路线', region: '北京', author: '秘密行动', time: '5小时前' },
  { id: 3, title: '杭州周末计划', region: '杭州', author: '城市观察员', coCreators: 3 },
  { id: 4, title: '上海城市漫游', region: '上海', author: '江浙沪之旅', coCreators: 3 },
  { id: 5, title: '青岛啤酒节', region: '青岛', author: '啤酒达人', time: '2小时前' },
  { id: 6, title: '成都美食探店', region: '成都', author: '吃货小王', time: '3小时前', coCreators: 2 },
  { id: 7, title: '西安古城墙', region: '西安', author: '历史爱好者', time: '6小时前', coCreators: 4 },
  { id: 8, title: '三亚海滩度假', region: '三亚', author: '度假达人', time: '4小时前' },
];

/**
 * 默认分组和地点：给默认攻略提供基础地点内容。
 */
const defaultGroups: SimpleGroup[] = [
  { id: 1, guideId: 1, name: '故宫周边', sortOrder: 1, places: [
    { id: 1, groupId: 1, name: '故宫博物院', address: '东城区景山前街4号', lat: 39.9163, lng: 116.3972, description: '明清皇宫', sortOrder: 1, category: 'scenic' }
  ] },
  { id: 2, guideId: 2, name: '第一天', sortOrder: 1, places: [
    { id: 2, groupId: 2, name: '天安门广场', address: '东城区东长安街', lat: 39.9055, lng: 116.3976, description: '世界最大广场', sortOrder: 1, category: 'scenic' }
  ] },
  { id: 3, guideId: 3, name: '春熙路片区', sortOrder: 1, places: [
    { id: 3, groupId: 3, name: '龙抄手总店', address: '春熙路南段6-8号', lat: 30.6572, lng: 104.0819, description: '老字号抄手', sortOrder: 1, category: 'food' }
  ] }
];

/**
 * 默认用户资料：用户还没编辑资料前，个人页显示这一份数据。
 */
const defaultProfile: UserProfile = {
  nickname: '潼婷婷潼',
  bio: '世界那么大，我想去看看',
  avatar: '',
  updatedAt: Date.now()
};

/**
 * 初始化数据库：页面进入时先调用，确保表已经创建、默认数据已经写入。
 */
export async function initDatabase(context: common.UIAbilityContext): Promise<void> {
  if (databaseReady && rdbStore !== undefined) {
    return;
  }

  rdbStore = await relationalStore.getRdbStore(context, STORE_CONFIG);
  await createTables();
  await seedDefaultData();
  databaseReady = true;
}

// 创建所有表，并对老版本数据库补充新字段。
// CREATE TABLE IF NOT EXISTS：表不存在才创建。
// ALTER TABLE：给已经存在的旧表补字段，失败一般表示字段已经存在。
async function createTables(): Promise<void> {
  const store = getStore();
  // guides：攻略主表，保存名称、地区、状态、封面和更新时间。
  await store.executeSql(`CREATE TABLE IF NOT EXISTS guides (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    region TEXT NOT NULL,
    places INTEGER NOT NULL,
    status INTEGER NOT NULL,
    co_creators INTEGER NOT NULL DEFAULT 0,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL DEFAULT 0,
    cover_image TEXT
  )`);

  // tips：首页推荐表，用来展示非用户自己创建的推荐攻略。
  await store.executeSql(`CREATE TABLE IF NOT EXISTS tips (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    region TEXT NOT NULL,
    author TEXT NOT NULL,
    time_text TEXT,
    co_creators INTEGER NOT NULL DEFAULT 0
  )`);

  // place_groups：地点分组表，一个攻略可以分成多天或多个区域。
  await store.executeSql(`CREATE TABLE IF NOT EXISTS place_groups (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    guide_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    sort_order INTEGER NOT NULL DEFAULT 0
  )`);

  // places：地点表，保存地点名称、地址、分类、图片和详情字段。
  await store.executeSql(`CREATE TABLE IF NOT EXISTS places (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    guide_id INTEGER NOT NULL,
    group_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    address TEXT NOT NULL,
    lat REAL NOT NULL DEFAULT 0,
    lng REAL NOT NULL DEFAULT 0,
    description TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL DEFAULT 0,
    sort_order INTEGER NOT NULL DEFAULT 0,
    category TEXT NOT NULL DEFAULT 'scenic',
    duration TEXT,
    cost TEXT,
    rating INTEGER NOT NULL DEFAULT 0,
    opening_hours TEXT,
    phone TEXT,
    image_uri TEXT
  )`);

  // user_profile：个人资料表，只保存一条用户资料。
  await store.executeSql(`CREATE TABLE IF NOT EXISTS user_profile (
    id INTEGER PRIMARY KEY,
    nickname TEXT NOT NULL,
    bio TEXT NOT NULL,
    avatar TEXT,
    updated_at INTEGER NOT NULL
  )`);

  // guide_likes：点赞表，记录用户点过赞的攻略。
  await store.executeSql(`CREATE TABLE IF NOT EXISTS guide_likes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    guide_id INTEGER NOT NULL,
    item_type TEXT NOT NULL DEFAULT 'guide',
    created_at INTEGER NOT NULL
  )`);

  // guide_favorites：收藏表，记录用户收藏过的攻略。
  await store.executeSql(`CREATE TABLE IF NOT EXISTS guide_favorites (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    guide_id INTEGER NOT NULL,
    item_type TEXT NOT NULL DEFAULT 'guide',
    created_at INTEGER NOT NULL
  )`);

  // view_history：最近浏览表，首页会按 viewed_at 倒序取多条记录。
  await store.executeSql(`CREATE TABLE IF NOT EXISTS view_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    guide_id INTEGER NOT NULL,
    item_type TEXT NOT NULL DEFAULT 'guide',
    title TEXT NOT NULL,
    region TEXT,
    places INTEGER NOT NULL DEFAULT 0,
    viewed_at INTEGER NOT NULL
  )`);

  try {
    await store.executeSql(`ALTER TABLE places ADD COLUMN sort_order INTEGER NOT NULL DEFAULT 0`);
  } catch (e) {
    // Column already exists.
  }
  try {
    await store.executeSql(`ALTER TABLE places ADD COLUMN category TEXT NOT NULL DEFAULT 'scenic'`);
  } catch (e) {
    // Column already exists.
  }
  try {
    await store.executeSql(`ALTER TABLE places ADD COLUMN duration TEXT`);
  } catch (e) {
    // Column already exists.
  }
  try {
    await store.executeSql(`ALTER TABLE places ADD COLUMN cost TEXT`);
  } catch (e) {
    // Column already exists.
  }
  try {
    await store.executeSql(`ALTER TABLE places ADD COLUMN rating INTEGER NOT NULL DEFAULT 0`);
  } catch (e) {
    // Column already exists.
  }
  try {
    await store.executeSql(`ALTER TABLE places ADD COLUMN opening_hours TEXT`);
  } catch (e) {
    // Column already exists.
  }
  try {
    await store.executeSql(`ALTER TABLE places ADD COLUMN phone TEXT`);
  } catch (e) {
    // Column already exists.
  }
  try {
    await store.executeSql(`ALTER TABLE places ADD COLUMN image_uri TEXT`);
  } catch (e) {
    // Column already exists.
  }
  try {
    await store.executeSql(`ALTER TABLE guides ADD COLUMN updated_at INTEGER NOT NULL DEFAULT 0`);
  } catch (e) {
    // Column already exists.
  }
  try {
    await store.executeSql(`ALTER TABLE guides ADD COLUMN cover_image TEXT`);
  } catch (e) {
    // Column already exists.
  }
  try {
    await store.executeSql(`ALTER TABLE places ADD COLUMN updated_at INTEGER NOT NULL DEFAULT 0`);
  } catch (e) {
    // Column already exists.
  }
  await store.executeSql(`UPDATE guides SET updated_at = created_at WHERE updated_at = 0`);
  await store.executeSql(`UPDATE places SET updated_at = created_at WHERE updated_at = 0`);
  try {
    await store.executeSql(`ALTER TABLE guide_likes ADD COLUMN item_type TEXT NOT NULL DEFAULT 'guide'`);
  } catch (e) {
    // Column already exists.
  }
  try {
    await store.executeSql(`ALTER TABLE guide_favorites ADD COLUMN item_type TEXT NOT NULL DEFAULT 'guide'`);
  } catch (e) {
    // Column already exists.
  }
}

async function seedDefaultData(): Promise<void> {
  const store = getStore();
  /**
   * 先检查表里有没有数据，没有才插入默认数据，避免每次启动都重复插入。
   */
  const guidePredicates = new relationalStore.RdbPredicates('guides');
  const guideResult = await store.query(guidePredicates, ['id']);
  const hasGuides = guideResult.rowCount > 0;
  guideResult.close();

  if (!hasGuides) {
    for (const guide of defaultGuides) {
      await insertGuideRecord(guide);
    }
  }

  const tipPredicates = new relationalStore.RdbPredicates('tips');
  const tipResult = await store.query(tipPredicates, ['id']);
  const hasTips = tipResult.rowCount > 0;
  tipResult.close();

  if (!hasTips) {
    for (const tip of defaultTips) {
      await insertTipRecord(tip);
    }
  }

  const groupPredicates = new relationalStore.RdbPredicates('place_groups');
  const groupResult = await store.query(groupPredicates, ['id']);
  const hasGroups = groupResult.rowCount > 0;
  groupResult.close();

  if (!hasGroups) {
    for (const group of defaultGroups) {
      const groupId = await insertGroupRecord(group);
      if (group.places) {
        for (const place of group.places) {
          await insertPlaceRecord(group.guideId || 0, groupId, place);
        }
      }
      await updateGuidePlaceCount(group.guideId || 0);
    }
  }

  const profilePredicates = new relationalStore.RdbPredicates('user_profile');
  const profileResult = await store.query(profilePredicates, ['id']);
  const hasProfile = profileResult.rowCount > 0;
  profileResult.close();

  if (!hasProfile) {
    await insertProfileRecord(defaultProfile);
  }
}

// 获取数据库连接。没有初始化就调用会报错，所以页面要先执行 initDatabase。
function getStore(): relationalStore.RdbStore {
  if (rdbStore === undefined) {
    throw new Error('Database has not been initialized.');
  }
  return rdbStore;
}

// 插入攻略记录：只负责写 guides 表，返回数据库生成的 id。
async function insertGuideRecord(guide: SimpleGuide): Promise<number> {
  const createdAt = guide.createdAt || Date.now();
  const values: relationalStore.ValuesBucket = {
    name: guide.name,
    region: guide.region,
    places: guide.places,
    status: guide.status,
    co_creators: guide.coCreators || 0,
    created_at: createdAt,
    updated_at: guide.updatedAt || createdAt,
    cover_image: guide.coverImage || ''
  };
  return await getStore().insert('guides', values);
}

// 插入推荐攻略记录：用于初始化 tips 表。
async function insertTipRecord(tip: SimpleTip): Promise<number> {
  const values: relationalStore.ValuesBucket = {
    title: tip.title,
    region: tip.region,
    author: tip.author,
    time_text: tip.time || '',
    co_creators: tip.coCreators || 0
  };
  return await getStore().insert('tips', values);
}

// 插入地点分组记录：一个分组属于某个 guideId。
async function insertGroupRecord(group: SimpleGroup): Promise<number> {
  const values: relationalStore.ValuesBucket = {
    guide_id: group.guideId || 0,
    name: group.name,
    sort_order: group.sortOrder || 0
  };
  return await getStore().insert('place_groups', values);
}

// 插入地点记录：地点属于攻略和分组，详情字段为空时用空字符串保存。
async function insertPlaceRecord(guideId: number, groupId: number, place: SimplePlace): Promise<number> {
  const values: relationalStore.ValuesBucket = {
    guide_id: guideId,
    group_id: groupId,
    name: place.name,
    address: place.address,
    lat: place.lat,
    lng: place.lng,
    description: place.description || '',
    created_at: place.createdAt || Date.now(),
    updated_at: place.updatedAt || place.createdAt || Date.now(),
    sort_order: place.sortOrder || 0,
    category: place.category || 'scenic',
    duration: place.duration || '',
    cost: place.cost || '',
    rating: place.rating || 0,
    opening_hours: place.openingHours || '',
    phone: place.phone || '',
    image_uri: place.imageUri || ''
  };
  return await getStore().insert('places', values);
}

// 插入用户资料：当前项目只使用 id=1 的一条资料。
async function insertProfileRecord(profile: UserProfile): Promise<number> {
  const values: relationalStore.ValuesBucket = {
    id: 1,
    nickname: profile.nickname,
    bio: profile.bio,
    avatar: profile.avatar || '',
    updated_at: profile.updatedAt || Date.now()
  };
  return await getStore().insert('user_profile', values);
}

/**
 * 创建新攻略。外部页面调用这个方法，不需要关心数据库字段细节。
 */
export async function createGuide(name: string, region: string): Promise<number> {
  const safeName = name.trim().length > 0 ? name.trim() : '新建攻略';
  const safeRegion = region.trim().length > 0 ? region.trim() : '未选择';
  const now = Date.now();

  return await insertGuideRecord({
    id: 0,
    name: safeName,
    region: safeRegion,
    places: 0,
    status: 0,
    createdAt: now,
    updatedAt: now
  });
}

/**
 * 根据 id 查询一条攻略，并补上封面图片。
 */
export async function getGuideById(guideId: number): Promise<SimpleGuide | undefined> {
  const predicates = new relationalStore.RdbPredicates('guides');
  predicates.equalTo('id', guideId);
  const resultSet = await getStore().query(predicates, ['id', 'name', 'region', 'places', 'status', 'co_creators', 'created_at', 'updated_at', 'cover_image']);
  const guides = readGuides(resultSet);
  resultSet.close();
  await attachGuideCoverImages(guides);
  return guides.length > 0 ? guides[0] : undefined;
}

/**
 * 查询某个攻略下的所有分组，并把每个分组的地点一起查出来。
 */
export async function getGroupsWithPlacesByGuideId(guideId: number): Promise<SimpleGroup[]> {
  const predicates = new relationalStore.RdbPredicates('place_groups');
  predicates.equalTo('guide_id', guideId);
  predicates.orderByAsc('sort_order');
  const resultSet = await getStore().query(predicates, ['id', 'guide_id', 'name', 'sort_order']);
  const groups = readGroups(resultSet);
  resultSet.close();

  for (const group of groups) {
    group.places = await getPlacesByGroupId(group.id);
  }
  return groups;
}

/**
 * 新建地点分组，并更新攻略的更新时间。
 */
export async function createPlaceGroup(guideId: number, name: string): Promise<number> {
  const safeName = name.trim().length > 0 ? name.trim() : '分组';
  const sortOrder = await getNextGroupSortOrder(guideId);
  const groupId = await insertGroupRecord({ id: 0, guideId: guideId, name: safeName, sortOrder: sortOrder });
  await touchGuideUpdatedAt(guideId);
  return groupId;
}

/**
 * 修改分组名称。
 */
export async function renamePlaceGroup(groupId: number, name: string): Promise<void> {
  const safeName = name.trim().length > 0 ? name.trim() : '分组';
  const guideId = await getGuideIdByGroupId(groupId);
  const predicates = new relationalStore.RdbPredicates('place_groups');
  predicates.equalTo('id', groupId);
  await getStore().update({ name: safeName }, predicates);
  await touchGuideUpdatedAt(guideId);
}

/**
 * 删除分组：先删分组下的地点，再删分组本身。
 */
export async function deletePlaceGroup(guideId: number, groupId: number): Promise<void> {
  const placePredicates = new relationalStore.RdbPredicates('places');
  placePredicates.equalTo('group_id', groupId);
  await getStore().delete(placePredicates);

  const groupPredicates = new relationalStore.RdbPredicates('place_groups');
  groupPredicates.equalTo('id', groupId);
  await getStore().delete(groupPredicates);
  await updateGuidePlaceCount(guideId);
}

/**
 * 创建地点：页面传入表单内容，这里负责整理默认值和排序值。
 */
export async function createPlace(guideId: number, groupId: number, name: string, address: string, description: string, duration: string = '', cost: string = '', rating: number = 0, openingHours: string = '', phone: string = '', imageUri: string = ''): Promise<number> {
  const sortOrder = await getNextPlaceSortOrder(groupId);
  const placeId = await insertPlaceRecord(guideId, groupId, {
    id: 0,
    groupId: groupId,
    name: name.trim().length > 0 ? name.trim() : '未命名地点',
    address: address.trim().length > 0 ? address.trim() : '未填写地址',
    lat: 0,
    lng: 0,
    description: description.trim(),
    createdAt: Date.now(),
    updatedAt: Date.now(),
    sortOrder: sortOrder,
    category: 'scenic',
    duration: duration.trim(),
    cost: cost.trim(),
    rating: rating,
    openingHours: openingHours.trim(),
    phone: phone.trim(),
    imageUri: imageUri
  });
  await updateGuidePlaceCount(guideId);
  return placeId;
}

/**
 * 修改地点：编辑地点弹窗保存时调用。
 */
export async function updatePlace(place: SimplePlace): Promise<void> {
  const guideId = place.guideId && place.guideId > 0 ? place.guideId : await getGuideIdByPlaceId(place.id);
  const predicates = new relationalStore.RdbPredicates('places');
  predicates.equalTo('id', place.id);
  await getStore().update({
    group_id: place.groupId || 0,
    name: place.name.trim().length > 0 ? place.name.trim() : '未命名地点',
    address: place.address.trim().length > 0 ? place.address.trim() : '未填写地址',
    lat: place.lat,
    lng: place.lng,
    description: place.description || '',
    sort_order: place.sortOrder || 0,
    category: place.category || 'scenic',
    duration: place.duration || '',
    cost: place.cost || '',
    rating: place.rating || 0,
    opening_hours: place.openingHours || '',
    phone: place.phone || '',
    image_uri: place.imageUri || '',
    updated_at: Date.now()
  }, predicates);
  await touchGuideUpdatedAt(guideId);
}

/**
 * 修改攻略名称。
 */
export async function updateGuideName(guideId: number, name: string): Promise<void> {
  const safeName = name.trim().length > 0 ? name.trim() : '新建攻略';
  const predicates = new relationalStore.RdbPredicates('guides');
  predicates.equalTo('id', guideId);
  await getStore().update({ name: safeName, updated_at: Date.now() }, predicates);
}

/**
 * 修改攻略封面：保存图片 uri 到 guides.cover_image 字段。
 */
export async function updateGuideCoverImage(guideId: number, coverImage: string): Promise<void> {
  if (guideId <= 0) {
    return;
  }
  const predicates = new relationalStore.RdbPredicates('guides');
  predicates.equalTo('id', guideId);
  await getStore().update({ cover_image: coverImage, updated_at: Date.now() }, predicates);
}

/**
 * 修改地点分类：景点、美食、住宿、娱乐、其他。
 */
export async function updatePlaceCategory(placeId: number, category: string): Promise<void> {
  const guideId = await getGuideIdByPlaceId(placeId);
  const predicates = new relationalStore.RdbPredicates('places');
  predicates.equalTo('id', placeId);
  await getStore().update({ category: category, updated_at: Date.now() }, predicates);
  await touchGuideUpdatedAt(guideId);
}

/**
 * 删除单个地点，并重新统计攻略地点数量。
 */
export async function deletePlace(guideId: number, placeId: number): Promise<void> {
  const predicates = new relationalStore.RdbPredicates('places');
  predicates.equalTo('id', placeId);
  await getStore().delete(predicates);
  await updateGuidePlaceCount(guideId);
}

/**
 * 保存地点拖动排序后的顺序。
 */
export async function updatePlacesSortOrder(placeIds: number[]): Promise<void> {
  let guideId = 0;
  if (placeIds.length > 0) {
    guideId = await getGuideIdByPlaceId(placeIds[0]);
  }
  for (let i = 0; i < placeIds.length; i++) {
    const predicates = new relationalStore.RdbPredicates('places');
    predicates.equalTo('id', placeIds[i]);
    await getStore().update({ sort_order: i + 1, updated_at: Date.now() }, predicates);
  }
  await touchGuideUpdatedAt(guideId);
}

/**
 * 修改攻略状态：0 未发布，1 已发布，2 回收站。
 */
export async function updateGuideStatus(guideId: number, status: number): Promise<void> {
  const predicates = new relationalStore.RdbPredicates('guides');
  predicates.equalTo('id', guideId);
  await getStore().update({ status: status, updated_at: Date.now() }, predicates);
}

/**
 * 彻底删除攻略：删除攻略、地点、分组和浏览历史。
 */
export async function deleteGuideForever(guideId: number): Promise<void> {
  const placePredicates = new relationalStore.RdbPredicates('places');
  placePredicates.equalTo('guide_id', guideId);
  await getStore().delete(placePredicates);

  const groupPredicates = new relationalStore.RdbPredicates('place_groups');
  groupPredicates.equalTo('guide_id', guideId);
  await getStore().delete(groupPredicates);

  const historyPredicates = new relationalStore.RdbPredicates('view_history');
  historyPredicates.equalTo('guide_id', guideId);
  historyPredicates.equalTo('item_type', 'guide');
  await getStore().delete(historyPredicates);

  const guidePredicates = new relationalStore.RdbPredicates('guides');
  guidePredicates.equalTo('id', guideId);
  await getStore().delete(guidePredicates);
}

export async function getUserProfile(): Promise<UserProfile> {
  /**
   * 读取用户资料；如果数据库中没有，就返回默认资料。
   */
  const predicates = new relationalStore.RdbPredicates('user_profile');
  predicates.equalTo('id', 1);
  const resultSet = await getStore().query(predicates, ['nickname', 'bio', 'avatar', 'updated_at']);
  let profile = defaultProfile;
  if (resultSet.goToNextRow()) {
    profile = {
      nickname: resultSet.getString(resultSet.getColumnIndex('nickname')),
      bio: resultSet.getString(resultSet.getColumnIndex('bio')),
      avatar: resultSet.getString(resultSet.getColumnIndex('avatar')),
      updatedAt: resultSet.getLong(resultSet.getColumnIndex('updated_at'))
    };
  }
  resultSet.close();
  return profile;
}

/**
 * 保存用户资料：先判断有没有资料，有就更新，没有就插入。
 */
export async function saveUserProfile(nickname: string, bio: string, avatar?: string): Promise<void> {
  let savedAvatar = avatar;
  if (savedAvatar === undefined) {
    const currentProfile = await getUserProfile();
    savedAvatar = currentProfile.avatar || '';
  }
  const safeProfile: UserProfile = {
    nickname: nickname.trim().length > 0 ? nickname.trim() : '旅行者',
    bio: bio.trim().length > 0 ? bio.trim() : '世界那么大，我想去看看',
    avatar: savedAvatar || '',
    updatedAt: Date.now()
  };

  const predicates = new relationalStore.RdbPredicates('user_profile');
  predicates.equalTo('id', 1);
  const rows = await getStore().update({
    nickname: safeProfile.nickname,
    bio: safeProfile.bio,
    avatar: safeProfile.avatar || '',
    updated_at: safeProfile.updatedAt || Date.now()
  }, predicates);

  if (rows === 0) {
    await insertProfileRecord(safeProfile);
  }
}

/**
 * 查询所有攻略，按创建时间倒序显示。
 */
export async function getAllGuides(): Promise<SimpleGuide[]> {
  const predicates = new relationalStore.RdbPredicates('guides');
  predicates.orderByDesc('updated_at');
  const resultSet = await getStore().query(predicates, ['id', 'name', 'region', 'places', 'status', 'co_creators', 'created_at', 'updated_at', 'cover_image']);
  const guides = readGuides(resultSet);
  resultSet.close();
  await attachGuideCoverImages(guides);
  return guides;
}

/**
 * 按攻略状态查询：个人页未发布、已发布、回收站会用到。
 */
export async function getGuidesByStatus(status: number): Promise<SimpleGuide[]> {
  const predicates = new relationalStore.RdbPredicates('guides');
  predicates.equalTo('status', status);
  predicates.orderByDesc('updated_at');
  const resultSet = await getStore().query(predicates, ['id', 'name', 'region', 'places', 'status', 'co_creators', 'created_at', 'updated_at', 'cover_image']);
  const guides = readGuides(resultSet);
  resultSet.close();
  await attachGuideCoverImages(guides);
  return guides;
}

/**
 * 判断某个攻略是否已点赞。
 */
export async function isGuideLiked(guideId: number, itemType: string = 'guide'): Promise<boolean> {
  return await hasGuideInteraction('guide_likes', guideId, itemType);
}

/**
 * 判断某个攻略是否已收藏。
 */
export async function isGuideFavorited(guideId: number, itemType: string = 'guide'): Promise<boolean> {
  return await hasGuideInteraction('guide_favorites', guideId, itemType);
}

/**
 * 切换点赞状态：已经点赞就取消，没点赞就新增。
 */
export async function toggleGuideLike(guideId: number, itemType: string = 'guide'): Promise<boolean> {
  return await toggleGuideInteraction('guide_likes', guideId, itemType);
}

/**
 * 切换收藏状态：已经收藏就取消，没收藏就新增。
 */
export async function toggleGuideFavorite(guideId: number, itemType: string = 'guide'): Promise<boolean> {
  return await toggleGuideInteraction('guide_favorites', guideId, itemType);
}

/**
 * 记录最近浏览：同一个攻略只保留一条最新记录。
 */
export async function recordGuideView(guideId: number, itemType: string, title: string, region: string, places: number): Promise<void> {
  if (guideId <= 0) {
    return;
  }
  const safeItemType = itemType && itemType.length > 0 ? itemType : 'guide';
  const predicates = new relationalStore.RdbPredicates('view_history');
  predicates.equalTo('guide_id', guideId);
  predicates.equalTo('item_type', safeItemType);
  await getStore().delete(predicates);

  const values: relationalStore.ValuesBucket = {
    guide_id: guideId,
    item_type: safeItemType,
    title: title.trim().length > 0 ? title.trim() : '未命名攻略',
    region: region.trim().length > 0 ? region.trim() : '未选择',
    places: places > 0 ? places : 0,
    viewed_at: Date.now()
  };
  await getStore().insert('view_history', values);
}

/**
 * 读取最近一条浏览记录。保留这个方法是为了兼容旧页面逻辑。
 */
export async function getRecentViewRecord(): Promise<RecentViewRecord | undefined> {
  const records = await getRecentViewRecords(1);
  return records.length > 0 ? records[0] : undefined;
}

/**
 * 读取多条最近浏览记录：首页横向历史记录使用。
 */
export async function getRecentViewRecords(limit: number = 5): Promise<RecentViewRecord[]> {
  const predicates = new relationalStore.RdbPredicates('view_history');
  predicates.orderByDesc('viewed_at');
  const resultSet = await getStore().query(predicates, ['guide_id', 'item_type', 'title', 'region', 'places', 'viewed_at']);
  const records: RecentViewRecord[] = [];
  while (resultSet.goToNextRow()) {
    records.push({
      guideId: resultSet.getLong(resultSet.getColumnIndex('guide_id')),
      itemType: resultSet.getString(resultSet.getColumnIndex('item_type')) || 'guide',
      title: resultSet.getString(resultSet.getColumnIndex('title')),
      region: resultSet.getString(resultSet.getColumnIndex('region')) || '',
      places: resultSet.getLong(resultSet.getColumnIndex('places')),
      viewedAt: resultSet.getLong(resultSet.getColumnIndex('viewed_at'))
    });
    if (records.length >= limit) {
      break;
    }
  }
  resultSet.close();
  return records;
}

/**
 * 个人页“赞过”列表。
 */
export async function getLikedGuides(): Promise<SimpleGuide[]> {
  return await getInteractionGuides('guide_likes');
}

/**
 * 个人页“收藏”列表。
 */
export async function getFavoriteGuides(): Promise<SimpleGuide[]> {
  return await getInteractionGuides('guide_favorites');
}

/**
 * 首页获取全部推荐攻略。
 */
export async function getAllTips(): Promise<SimpleTip[]> {
  const predicates = new relationalStore.RdbPredicates('tips');
  const resultSet = await getStore().query(predicates, ['id', 'title', 'region', 'author', 'time_text', 'co_creators']);
  const tips = readTips(resultSet);
  resultSet.close();
  return tips;
}

/**
 * 首页按城市筛选推荐攻略。
 */
export async function getTipsByRegion(region: string): Promise<SimpleTip[]> {
  if (!region || region.length === 0) {
    return await getAllTips();
  }

  const predicates = new relationalStore.RdbPredicates('tips');
  predicates.equalTo('region', region);
  const resultSet = await getStore().query(predicates, ['id', 'title', 'region', 'author', 'time_text', 'co_creators']);
  const tips = readTips(resultSet);
  resultSet.close();
  return tips;
}

/**
 * 查询全部地点，可用于搜索或统计。
 */
export async function getAllPlaces(): Promise<SimplePlace[]> {
  const predicates = new relationalStore.RdbPredicates('places');
  predicates.orderByDesc('updated_at');
  const resultSet = await getStore().query(predicates, ['id', 'guide_id', 'group_id', 'name', 'address', 'lat', 'lng', 'description', 'created_at', 'updated_at', 'sort_order', 'category', 'duration', 'cost', 'rating', 'opening_hours', 'phone', 'image_uri']);
  const places = readPlaces(resultSet);
  resultSet.close();
  return places;
}

/**
 * 统计某个攻略下有多少地点。
 */
export async function getGuidePlaceCount(guideId: number): Promise<number> {
  const predicates = new relationalStore.RdbPredicates('guides');
  predicates.equalTo('id', guideId);
  const resultSet = await getStore().query(predicates, ['places']);
  let count = 0;
  if (resultSet.goToNextRow()) {
    count = resultSet.getLong(resultSet.getColumnIndex('places'));
  }
  resultSet.close();
  return count;
}

// 查询某个分组下的地点，并按 sort_order 排序。
async function getPlacesByGroupId(groupId: number): Promise<SimplePlace[]> {
  const predicates = new relationalStore.RdbPredicates('places');
  predicates.equalTo('group_id', groupId);
  predicates.orderByAsc('sort_order');
  const resultSet = await getStore().query(predicates, ['id', 'guide_id', 'group_id', 'name', 'address', 'lat', 'lng', 'description', 'created_at', 'updated_at', 'sort_order', 'category', 'duration', 'cost', 'rating', 'opening_hours', 'phone', 'image_uri']);
  const places = readPlaces(resultSet);
  resultSet.close();
  return places;
}

// 获取下一个分组排序值。
async function getNextGroupSortOrder(guideId: number): Promise<number> {
  const groups = await getGroupsWithPlacesByGuideId(guideId);
  return groups.length + 1;
}

// 获取下一个地点排序值。
async function getNextPlaceSortOrder(groupId: number): Promise<number> {
  const places = await getPlacesByGroupId(groupId);
  return places.length + 1;
}

// 重新统计攻略地点数量并更新 guides.places。
async function updateGuidePlaceCount(guideId: number): Promise<void> {
  if (guideId <= 0) {
    return;
  }
  const predicates = new relationalStore.RdbPredicates('places');
  predicates.equalTo('guide_id', guideId);
  const resultSet = await getStore().query(predicates, ['id']);
  const count = resultSet.rowCount;
  resultSet.close();

  const guidePredicates = new relationalStore.RdbPredicates('guides');
  guidePredicates.equalTo('id', guideId);
  await getStore().update({ places: count, updated_at: Date.now() }, guidePredicates);
}

// 更新攻略更新时间。地点、分组、封面变化后会调用。
async function touchGuideUpdatedAt(guideId: number): Promise<void> {
  if (guideId <= 0) {
    return;
  }
  const predicates = new relationalStore.RdbPredicates('guides');
  predicates.equalTo('id', guideId);
  await getStore().update({ updated_at: Date.now() }, predicates);
}

// 通过地点 id 找到它所属的攻略 id。
async function getGuideIdByPlaceId(placeId: number): Promise<number> {
  if (placeId <= 0) {
    return 0;
  }
  const predicates = new relationalStore.RdbPredicates('places');
  predicates.equalTo('id', placeId);
  const resultSet = await getStore().query(predicates, ['guide_id']);
  let guideId = 0;
  if (resultSet.goToNextRow()) {
    guideId = resultSet.getLong(resultSet.getColumnIndex('guide_id'));
  }
  resultSet.close();
  return guideId;
}

// 通过分组 id 找到它所属的攻略 id。
async function getGuideIdByGroupId(groupId: number): Promise<number> {
  if (groupId <= 0) {
    return 0;
  }
  const predicates = new relationalStore.RdbPredicates('place_groups');
  predicates.equalTo('id', groupId);
  const resultSet = await getStore().query(predicates, ['guide_id']);
  let guideId = 0;
  if (resultSet.goToNextRow()) {
    guideId = resultSet.getLong(resultSet.getColumnIndex('guide_id'));
  }
  resultSet.close();
  return guideId;
}

// 给攻略列表补封面：优先用攻略自己的封面，没有就用第一个地点图片。
async function attachGuideCoverImages(guides: SimpleGuide[]): Promise<void> {
  for (const guide of guides) {
    if (!guide.coverImage || guide.coverImage.length === 0) {
      guide.coverImage = await getGuideCoverImage(guide.id);
    }
  }
}

// 从地点表中查找第一个图片作为攻略封面兜底。
async function getGuideCoverImage(guideId: number): Promise<string> {
  if (guideId <= 0) {
    return '';
  }
  const predicates = new relationalStore.RdbPredicates('places');
  predicates.equalTo('guide_id', guideId);
  predicates.orderByAsc('sort_order');
  const resultSet = await getStore().query(predicates, ['image_uri']);
  let coverImage = '';
  while (resultSet.goToNextRow()) {
    const imageUri = resultSet.getString(resultSet.getColumnIndex('image_uri')) || '';
    if (imageUri.length > 0) {
      coverImage = imageUri;
      break;
    }
  }
  resultSet.close();
  return coverImage;
}

// 判断点赞/收藏表里是否已有记录。
async function hasGuideInteraction(tableName: string, guideId: number, itemType: string): Promise<boolean> {
  const predicates = new relationalStore.RdbPredicates(tableName);
  predicates.equalTo('guide_id', guideId);
  predicates.equalTo('item_type', itemType);
  const resultSet = await getStore().query(predicates, ['id']);
  const exists = resultSet.rowCount > 0;
  resultSet.close();
  return exists;
}

// 通用的点赞/收藏切换逻辑，tableName 决定操作哪张表。
async function toggleGuideInteraction(tableName: string, guideId: number, itemType: string): Promise<boolean> {
  const predicates = new relationalStore.RdbPredicates(tableName);
  predicates.equalTo('guide_id', guideId);
  predicates.equalTo('item_type', itemType);
  const resultSet = await getStore().query(predicates, ['id']);
  const exists = resultSet.rowCount > 0;
  resultSet.close();

  const actionPredicates = new relationalStore.RdbPredicates(tableName);
  actionPredicates.equalTo('guide_id', guideId);
  actionPredicates.equalTo('item_type', itemType);
  if (exists) {
    await getStore().delete(actionPredicates);
    return false;
  }

  const values: relationalStore.ValuesBucket = {
    guide_id: guideId,
    item_type: itemType,
    created_at: Date.now()
  };
  await getStore().insert(tableName, values);
  return true;
}

// 读取点赞或收藏的攻略列表，同时支持首页推荐 tip 数据。
async function getInteractionGuides(tableName: string): Promise<SimpleGuide[]> {
  const predicates = new relationalStore.RdbPredicates(tableName);
  predicates.orderByDesc('created_at');
  const resultSet = await getStore().query(predicates, ['guide_id', 'item_type']);
  const guideIds: number[] = [];
  const itemTypes: string[] = [];
  while (resultSet.goToNextRow()) {
    guideIds.push(resultSet.getLong(resultSet.getColumnIndex('guide_id')));
    itemTypes.push(resultSet.getString(resultSet.getColumnIndex('item_type')) || 'guide');
  }
  resultSet.close();

  const guides: SimpleGuide[] = [];
  for (let i = 0; i < guideIds.length; i++) {
    if (itemTypes[i] === 'tip') {
      const tipGuide = await getTipAsGuide(guideIds[i]);
      if (tipGuide !== undefined) {
        guides.push(tipGuide);
      }
    } else {
      const guide = await getGuideById(guideIds[i]);
      if (guide !== undefined) {
        guide.sourceType = 'guide';
        guides.push(guide);
      }
    }
  }
  return guides;
}

// 把 tips 表中的推荐攻略转换成 SimpleGuide，方便个人页统一展示。
async function getTipAsGuide(tipId: number): Promise<SimpleGuide | undefined> {
  const predicates = new relationalStore.RdbPredicates('tips');
  predicates.equalTo('id', tipId);
  const resultSet = await getStore().query(predicates, ['id', 'title', 'region', 'co_creators']);
  let guide: SimpleGuide | undefined = undefined;
  if (resultSet.goToNextRow()) {
    guide = {
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      name: resultSet.getString(resultSet.getColumnIndex('title')),
      region: resultSet.getString(resultSet.getColumnIndex('region')),
      places: 0,
      status: 1,
      coCreators: resultSet.getLong(resultSet.getColumnIndex('co_creators')),
      sourceType: 'tip'
    };
  }
  resultSet.close();
  return guide;
}

// 把数据库 ResultSet 转成 SimpleGuide 数组。
function readGuides(resultSet: relationalStore.ResultSet): SimpleGuide[] {
  const guides: SimpleGuide[] = [];
  while (resultSet.goToNextRow()) {
    const guide: SimpleGuide = {
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      name: resultSet.getString(resultSet.getColumnIndex('name')),
      region: resultSet.getString(resultSet.getColumnIndex('region')),
      places: resultSet.getLong(resultSet.getColumnIndex('places')),
      status: resultSet.getLong(resultSet.getColumnIndex('status')),
      coCreators: resultSet.getLong(resultSet.getColumnIndex('co_creators')),
      createdAt: resultSet.getLong(resultSet.getColumnIndex('created_at')),
      updatedAt: resultSet.getLong(resultSet.getColumnIndex('updated_at')) || resultSet.getLong(resultSet.getColumnIndex('created_at')),
      coverImage: resultSet.getString(resultSet.getColumnIndex('cover_image')) || ''
    };
    guides.push(guide);
  }
  return guides;
}

// 把数据库 ResultSet 转成 SimpleGroup 数组。
function readGroups(resultSet: relationalStore.ResultSet): SimpleGroup[] {
  const groups: SimpleGroup[] = [];
  while (resultSet.goToNextRow()) {
    groups.push({
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      guideId: resultSet.getLong(resultSet.getColumnIndex('guide_id')),
      name: resultSet.getString(resultSet.getColumnIndex('name')),
      sortOrder: resultSet.getLong(resultSet.getColumnIndex('sort_order')),
      places: []
    });
  }
  return groups;
}

// 把数据库 ResultSet 转成 SimplePlace 数组。
function readPlaces(resultSet: relationalStore.ResultSet): SimplePlace[] {
  const places: SimplePlace[] = [];
  while (resultSet.goToNextRow()) {
    places.push({
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      guideId: resultSet.getLong(resultSet.getColumnIndex('guide_id')),
      groupId: resultSet.getLong(resultSet.getColumnIndex('group_id')),
      name: resultSet.getString(resultSet.getColumnIndex('name')),
      address: resultSet.getString(resultSet.getColumnIndex('address')),
      lat: resultSet.getDouble(resultSet.getColumnIndex('lat')),
      lng: resultSet.getDouble(resultSet.getColumnIndex('lng')),
      description: resultSet.getString(resultSet.getColumnIndex('description')),
      createdAt: resultSet.getLong(resultSet.getColumnIndex('created_at')),
      updatedAt: resultSet.getLong(resultSet.getColumnIndex('updated_at')) || resultSet.getLong(resultSet.getColumnIndex('created_at')),
      sortOrder: resultSet.getLong(resultSet.getColumnIndex('sort_order')),
      category: resultSet.getString(resultSet.getColumnIndex('category')),
      duration: resultSet.getString(resultSet.getColumnIndex('duration')),
      cost: resultSet.getString(resultSet.getColumnIndex('cost')),
      rating: resultSet.getLong(resultSet.getColumnIndex('rating')),
      openingHours: resultSet.getString(resultSet.getColumnIndex('opening_hours')),
      phone: resultSet.getString(resultSet.getColumnIndex('phone')),
      imageUri: resultSet.getString(resultSet.getColumnIndex('image_uri'))
    });
  }
  return places;
}

// 把数据库 ResultSet 转成 SimpleTip 数组。
function readTips(resultSet: relationalStore.ResultSet): SimpleTip[] {
  const tips: SimpleTip[] = [];
  while (resultSet.goToNextRow()) {
    tips.push({
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      title: resultSet.getString(resultSet.getColumnIndex('title')),
      region: resultSet.getString(resultSet.getColumnIndex('region')),
      author: resultSet.getString(resultSet.getColumnIndex('author')),
      time: resultSet.getString(resultSet.getColumnIndex('time_text')),
      coCreators: resultSet.getLong(resultSet.getColumnIndex('co_creators'))
    });
  }
  return tips;
}
