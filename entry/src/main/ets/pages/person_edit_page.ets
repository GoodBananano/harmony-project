/**
 * 个人信息编辑页面
 * 可以编辑头像、昵称、简介
 */
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { common } from '@kit.AbilityKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { getUserProfile, initDatabase, saveUserProfile, UserProfile } from './TravelDataStore';

@Entry
@Component
struct ProfileEditPage {
  /**
   * 表单状态：昵称、简介和头像。
   */
  @State nickname: string = '0717';
  @State bio: string = '世界那么大，我想去看看';
  @State avatar: string = '';

  /**
   * 控制输入框是否进入编辑状态，以及保存按钮是否处于保存中。
   */
  @State isEditingNickname: boolean = false;
  @State isEditingBio: boolean = false;
  @State isSaving: boolean = false;

  /**
   * 统一配色
   */
  private primaryColor: string = '#111111';
  private bgColor: string = '#F6F6F6';
  private textPrimary: string = '#102033';
  private textSecondary: string = '#5B6B7C';
  private customBorderColor: string = '#E6E6E6';

  /**
   * 页面进入时从数据库读取当前用户资料。
   */
  async aboutToAppear() {
    await initDatabase(getContext(this) as common.UIAbilityContext);
    const profile: UserProfile = await getUserProfile();
    this.nickname = profile.nickname;
    this.bio = profile.bio;
    this.avatar = profile.avatar || '';
  }

  /**
   * 页面主体：导航栏、头像、昵称、简介和保存按钮。
   */
  build() {
    Column() {
      // 顶部导航栏
      this.buildNavigationBar()

      /**
       * 内容区域
       */
      Scroll() {
        Column() {
          // 头像区域
          this.buildAvatarSection()

          // 昵称编辑
          this.buildSectionTitle('昵称')
          this.buildNicknameEditItem()

          // 简介编辑
          this.buildSectionTitle('简介')
          this.buildBioEditItem()

          // 保存按钮
          Button(this.isSaving ? '保存中...' : '保存修改')
            .width('90%').height(50)
            .backgroundColor(this.primaryColor).borderRadius(25)
            .fontSize(16).fontColor('#FFFFFF').fontWeight(600)
            .margin({ top: 40 })
            .shadow({ radius: 16, color: 'rgba(0,0,0,0.24)', offsetY: 6 })
            .enabled(!this.isSaving)
            .onClick(async () => { await this.saveProfile(); })
        }
        .width('100%')
        .padding({ bottom: 40 })
      }
      .layoutWeight(1)
      .backgroundColor(this.bgColor)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.bgColor)
    .onClick(() => {
      this.isEditingNickname = false;
      this.isEditingBio = false;
    })
  }

  async saveProfile() {
    /**
     * 保存资料到本地数据库，并返回个人页。
     */
    if (this.isSaving) {
      return;
    }
    this.isSaving = true;
    try {
      await saveUserProfile(this.nickname, this.bio, this.avatar);
      promptAction.showToast({ message: '资料已保存' });
      this.isEditingNickname = false;
      this.isEditingBio = false;
      router.replaceUrl({ url: 'pages/person_page' });
    } finally {
      this.isSaving = false;
    }
  }

  async selectAvatarImage() {
    // 调用系统相册选择头像，选择成功后保存图片 uri。
    try {
      const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
      photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;
      const photoPicker = new photoAccessHelper.PhotoViewPicker();
      const photoSelectResult = await photoPicker.select(photoSelectOptions);
      if (photoSelectResult.photoUris.length > 0) {
        this.avatar = photoSelectResult.photoUris[0];
        promptAction.showToast({ message: '头像已选择' });
      }
    } catch (e) {
      promptAction.showToast({ message: '选择头像失败' });
    }
  }

  /**
   * 构建顶部导航栏
   */
  /**
   * 顶部导航栏，包含返回、标题和保存按钮。
   */
  @Builder
  buildNavigationBar() {
    Row() {
      /**
       * 返回按钮
       */
      Row() {
        Image($r('app.media.ic_back')).width(22).height(22)
      }
      .width(44).height(44)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .onClick(() => { router.back(); })

      Blank()

      Text('个人信息')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.textPrimary)

      Blank()

      Row()
        .width(44)
    }
    .width('100%')
    .height(56)
    .padding({ left: 4, right: 16 })
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 0.5 }, color: this.customBorderColor })
  }

  /**
   * 构建区域标题
   */
  /**
   * 小标题 Builder，昵称和简介区域共用。
   */
  @Builder
  buildSectionTitle(title: string) {
    Text(title)
      .fontSize(14)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.textSecondary)
      .width('90%')
      .margin({ top: 24, bottom: 10 })
  }

  /**
   * 构建头像区域
   */
  /**
   * 头像区域：显示当前头像，点击可重新选择。
   */
  @Builder
  buildAvatarSection() {
    Column() {
      Stack() {
        Circle().width(96).height(96).stroke(this.primaryColor).strokeWidth(2).fill('transparent')
        if (this.avatar.length > 0) {
          Image(this.avatar).width(88).height(88).objectFit(ImageFit.Cover).borderRadius(44)
        } else {
          Circle().width(88).height(88).fill('#EFEFEF')
        }

        /**
         * 编辑图标
         */
        Row() {
          Image($r('app.media.ic_edit_white')).width(16).height(16)
        }
        .width(28).height(28).backgroundColor(this.primaryColor).borderRadius(14)
        .justifyContent(FlexAlign.Center).alignItems(VerticalAlign.Center)
        .position({ x: 66, y: 66 })
        .shadow({ radius: 8, color: 'rgba(0,0,0,0.22)', offsetY: 2 })
      }
      .width(96)
      .height(96)
      .onClick(async () => {
        await this.selectAvatarImage();
      })

      Text('点击更换头像')
        .fontSize(13)
        .fontColor(this.primaryColor)
        .margin({ top: 12 })
        .onClick(async () => {
          await this.selectAvatarImage();
        })
    }
    .width('100%')
    .padding({ top: 24, bottom: 8 })
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#FFFFFF')
    .margin({ top: 12 })
  }

  /**
   * 构建昵称编辑项
   */
  /**
   * 昵称编辑项：点击后切换为输入框。
   */
  @Builder
  buildNicknameEditItem() {
    if (this.isEditingNickname) {
      TextInput({ placeholder: '请输入昵称', text: this.nickname })
        .width('90%')
        .height(48)
        .backgroundColor('#FFFFFF')
        .border({
          width: 1.5,
          color: this.primaryColor,
          radius: 14
        })
        .fontSize(15)
        .fontColor(this.textPrimary)
        .padding({ left: 16, right: 16 })
        .onChange((text: string) => {
          this.nickname = text;
        })
        .onSubmit(() => {
          this.isEditingNickname = false;
        })
        .onBlur(() => {
          this.isEditingNickname = false;
        })
        .caretColor(this.primaryColor)
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: -8 })))
    } else {
      Row() {
        Text(this.nickname)
          .fontSize(15)
          .fontColor(this.textPrimary)
          .layoutWeight(1)

        Image($r('app.media.ic_next')).width(20).height(20)
      }
      .width('90%')
      .height(48)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FFFFFF')
      .border({
        width: 1,
        color: this.customBorderColor,
        radius: 14
      })
      .shadow({
        radius: 4,
        color: 'rgba(0,0,0,0.08)',
        offsetX: 0,
        offsetY: 1
      })
      .onClick(() => {
        this.isEditingNickname = true;
      })
    }
  }

  /**
   * 构建简介编辑项
   */
  /**
   * 简介编辑项：点击后切换为输入框。
   */
  @Builder
  buildBioEditItem() {
    if (this.isEditingBio) {
      TextInput({ placeholder: '请输入个人简介', text: this.bio })
        .width('90%')
        .height(48)
        .backgroundColor('#FFFFFF')
        .border({
          width: 1.5,
          color: this.primaryColor,
          radius: 14
        })
        .fontSize(15)
        .fontColor(this.textPrimary)
        .padding({ left: 16, right: 16 })
        .onChange((text: string) => {
          this.bio = text;
        })
        .onSubmit(() => {
          this.isEditingBio = false;
        })
        .onBlur(() => {
          this.isEditingBio = false;
        })
        .caretColor(this.primaryColor)
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: -8 })))
    } else {
      Row() {
        Text(this.bio)
          .fontSize(15)
          .fontColor(this.textPrimary)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Image($r('app.media.ic_next')).width(20).height(20)
      }
      .width('90%')
      .height(48)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FFFFFF')
      .border({
        width: 1,
        color: this.customBorderColor,
        radius: 14
      })
      .shadow({
        radius: 4,
        color: 'rgba(0,0,0,0.08)',
        offsetX: 0,
        offsetY: 1
      })
      .onClick(() => {
        this.isEditingBio = true;
      })
    }
  }
}
