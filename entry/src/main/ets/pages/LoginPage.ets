import { router } from '@kit.ArkUI'; // 页面跳转
import { School } from '../model/School'; // 学校数据模型
import { Api } from '../service/Api'; // 向服务器拉学校名单
import { MockData } from '../service/MockData'; // 本地学校名单，先顶上，避免白屏
import { SchoolPicker } from '../components/SchoolPicker'; // 学校列表，自定义组件
import { PrimaryButton } from '../components/PrimaryButton'; // 主按钮，自定义组件
import { BodyProfile } from '../components/BodyProfile'; // 性别和经期设置
import { WeatherChip } from '../components/WeatherChip'; // 右上角天气
import { showToast } from '../utils/Toast'; // 缺信息时弹出提示

@Entry // 路由入口页，main_pages.json 里注册后才能打开
@Component
struct LoginPage {
  // @State：变了就刷新这一页
  @State keyword: string = ''; // 搜索框里正在打的字
  @State query: string = ''; // 点搜索后才生效的关键字
  @State nickname: string = ''; // 昵称
  @State @Watch('onSchool') selectedId: string = ''; // 选中的学校编号；一变就调用 onSchool
  @State agreed: boolean = false; // 是否勾选协议
  @State phase: string = 'loading'; // loading 显示占位，ready 显示学校列表
  @State schools: School[] = []; // 学校数组
  @State offline: boolean = false;

  aboutToAppear(): void { // 页面即将出现时走一次
    this.schools = MockData.schools(); // 先用本地名单
    if (this.schools.length > 0) {
      this.selectedId = this.schools[0].id; // 默认选第一所
    }
    this.phase = 'ready';
    Api.loadSchools().then((list: School[]) => { // 异步要服务器名单，回来再换
      if (list.length > 0) {
        this.schools = list;
        if (this.selectedId.length === 0) {
          this.selectedId = list[0].id;
        }
      }
    });
  }

  build() { // 声明式 UI，这里写什么屏幕上就是什么
    Scroll() { // 内容超出可以滚动
      Column() { // 纵向排列
        Row() { // 标题行，横向排列
          Column()
            .width(8)
            .height(24)
            .borderRadius(4)
            .backgroundColor($r('app.color.accent')) // $r 读 resources 里的颜色
            .margin({ right: 8 })
          Text($r('app.string.login_brand'))
            .fontSize($r('app.float.font_display'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.ink'))
            .layoutWeight(1) // 占满剩余宽度，把天气挤到右边
          WeatherChip()
        }
        .width('100%')
        .margin({ top: 36 })
        .alignItems(VerticalAlign.Center)
        Text($r('app.string.login_sub'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_3'))
          .margin({ top: 8 })
        Column() {
          TextInput({ text: this.nickname, placeholder: $r('app.string.nickname_hint') })
            .height($r('app.float.input_height'))
            .placeholderColor($r('app.color.ink_3'))
            .fontColor($r('app.color.ink'))
            .backgroundColor($r('app.color.surface'))
            .borderRadius($r('app.float.btn_radius'))
            .border({ width: 1, color: $r('app.color.line') })
            .onChange((value: string) => {
              this.nickname = value; // 输入绑定到 @State，界面跟着变
            })
          BodyProfile()
          Text($r('app.string.school_pick'))
            .fontSize($r('app.float.font_cap'))
            .fontColor($r('app.color.ink_3'))
            .margin({ top: 16 })
          Row() {
            TextInput({ text: this.keyword, placeholder: $r('app.string.search_school') })
              .layoutWeight(1)
              .height(42)
              .placeholderColor($r('app.color.ink_3'))
              .fontColor($r('app.color.ink'))
              .backgroundColor($r('app.color.paper'))
              .borderRadius($r('app.float.tag_radius'))
              .border({ width: 1, color: $r('app.color.line') })
              .onChange((value: string) => {
                this.keyword = value;
              })
              .onSubmit(() => this.search()) // 键盘回车也搜索
            Button($r('app.string.search_action'))
              .width(72)
              .height(42)
              .margin({ left: 8 })
              .fontSize($r('app.float.font_sub'))
              .fontColor($r('app.color.surface'))
              .backgroundColor($r('app.color.accent'))
              .borderRadius($r('app.float.tag_radius'))
              .onClick(() => this.search())
          }
          .width('100%')
          .margin({ top: 12 })
          if (this.phase === 'loading') { // 条件渲染：加载中先出灰块
            Column().width('100%').height(48).backgroundColor($r('app.color.paper_deep')).borderRadius(12).margin({ top: 12 })
          } else {
            // $selectedId 是双向绑定，列表里选中会写回本页
            SchoolPicker({ selectedId: $selectedId, keyword: this.query, schools: this.schools })
          }
        }
        .width('100%')
        .padding(16)
        .margin({ top: 24 })
        .backgroundColor($r('app.color.surface'))
        .borderRadius($r('app.float.card_radius'))
        .border({ width: 1, color: $r('app.color.line') })
        Row() {
          Checkbox({ name: 'agree' })
            .select(this.agreed)
            .selectedColor($r('app.color.accent'))
            .onChange((value: boolean) => {
              this.agreed = value;
            })
          Text($r('app.string.agreement'))
            .fontSize($r('app.float.font_cap'))
            .fontColor($r('app.color.ink_3'))
            .margin({ left: 8 })
        }
        .margin({ top: 24 })
        if (!this.canEnter()) {
          Text(this.blockReason())
            .fontSize($r('app.float.font_cap'))
            .fontColor($r('app.color.accent'))
            .margin({ top: 12 })
        }
        PrimaryButton({
          label: $r('app.string.enter_circle'),
          disabled: false, // 按钮一直可点，缺什么在 enter 里提示
          onTap: (): void => this.enter()
        })
          .margin({ top: 12, bottom: 32 })
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .backgroundColor($r('app.color.paper'))
  }

  private search(): void {
    this.query = this.keyword.trim(); // 去掉首尾空格后再过滤列表
  }

  private onSchool(): void { // @Watch 触发：选校后把城市交给天气
    const school = this.current();
    if (school.city.length > 0) {
      AppStorage.setOrCreate('schoolCity', school.city); // 全局存储，别的页面也能读
    }
  }

  private blockReason(): Resource { // 缺哪一项，提示哪一句
    if (this.nickname.trim().length === 0) {
      return $r('app.string.need_name');
    }
    if (this.selectedId.length === 0) {
      return $r('app.string.need_school');
    }
    return $r('app.string.need_agree');
  }

  private canEnter(): boolean { // 昵称、学校、协议都有才算能进
    return this.nickname.trim().length > 0 && this.selectedId.length > 0 && this.agreed;
  }

  private enter(): void {
    if (this.nickname.trim().length === 0) {
      showToast($r('app.string.need_name'));
      return; // 缺昵称，停在这一页
    }
    if (this.selectedId.length === 0) {
      showToast($r('app.string.need_school'));
      return;
    }
    if (!this.agreed) {
      showToast($r('app.string.need_agree'));
      return;
    }
    const school = this.current();
    AppStorage.setOrCreate('token', 'local-session'); // 本机登录标记，没有账号服务器
    AppStorage.setOrCreate('userId', 'u1');
    AppStorage.setOrCreate('schoolId', school.id); // 后面大厅、广场都按这个学校过滤
    AppStorage.setOrCreate('schoolName', school.name);
    AppStorage.setOrCreate('nickname', this.nickname.trim());
    Api.ping('login.json', `{"schoolId":"${school.id}"}`); // 通知服务器这次选了哪所学校
    router.replaceUrl({ url: 'pages/HomePage' }); // 换掉登录页，返回键回不来
  }

  private current(): School { // 用选中的编号找出学校对象
    for (let i = 0; i < this.schools.length; i++) {
      if (this.schools[i].id === this.selectedId) {
        return this.schools[i];
      }
    }
    return this.schools.length > 0 ? this.schools[0] : School.of('', '', '');
  }
}
