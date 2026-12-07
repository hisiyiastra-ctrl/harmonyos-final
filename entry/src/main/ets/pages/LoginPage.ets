import { router } from '@kit.ArkUI';
import { School } from '../model/School';
import { Api } from '../service/Api';
import { MockData } from '../service/MockData';
import { SchoolPicker } from '../components/SchoolPicker';
import { PrimaryButton } from '../components/PrimaryButton';
import { BodyProfile } from '../components/BodyProfile';
import { WeatherChip } from '../components/WeatherChip';
import { showToast } from '../utils/Toast';

@Entry
@Component
struct LoginPage {
  // @State：学校搜索关键字
  @State keyword: string = '';
  @State query: string = '';
  // @State：称呼输入
  @State nickname: string = '';
  // @State：当前选中的学校
  @State @Watch('onSchool') selectedId: string = '';
  // @State：是否勾选协议
  @State agreed: boolean = false;
  // @State：学校列表三态
  @State phase: string = 'loading';
  @State schools: School[] = [];
  @State offline: boolean = false;

  aboutToAppear(): void {
    this.schools = MockData.schools();
    if (this.schools.length > 0) {
      this.selectedId = this.schools[0].id;
    }
    this.phase = 'ready';
    Api.loadSchools().then((list: School[]) => {
      if (list.length > 0) {
        this.schools = list;
        if (this.selectedId.length === 0) {
          this.selectedId = list[0].id;
        }
      }
    });
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column()
            .width(8)
            .height(24)
            .borderRadius(4)
            .backgroundColor($r('app.color.accent'))
            .margin({ right: 8 })
          Text($r('app.string.login_brand'))
            .fontSize($r('app.float.font_display'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.ink'))
            .layoutWeight(1)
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
              this.nickname = value;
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
              .onSubmit(() => this.search())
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
          if (this.phase === 'loading') {
            Column().width('100%').height(48).backgroundColor($r('app.color.paper_deep')).borderRadius(12).margin({ top: 12 })
          } else {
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
          disabled: false,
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
    this.query = this.keyword.trim();
  }

  private onSchool(): void {
    const school = this.current();
    if (school.city.length > 0) {
      AppStorage.setOrCreate('schoolCity', school.city);
    }
  }

  private blockReason(): Resource {
    if (this.nickname.trim().length === 0) {
      return $r('app.string.need_name');
    }
    if (this.selectedId.length === 0) {
      return $r('app.string.need_school');
    }
    return $r('app.string.need_agree');
  }

  private canEnter(): boolean {
    return this.nickname.trim().length > 0 && this.selectedId.length > 0 && this.agreed;
  }

  private enter(): void {
    if (this.nickname.trim().length === 0) {
      showToast($r('app.string.need_name'));
      return;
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
    AppStorage.setOrCreate('token', 'local-session');
    AppStorage.setOrCreate('userId', 'u1');
    AppStorage.setOrCreate('schoolId', school.id);
    AppStorage.setOrCreate('schoolName', school.name);
    AppStorage.setOrCreate('nickname', this.nickname.trim());
    Api.ping('login.json', `{"schoolId":"${school.id}"}`);
    router.replaceUrl({ url: 'pages/HomePage' });
  }

  private current(): School {
    for (let i = 0; i < this.schools.length; i++) {
      if (this.schools[i].id === this.selectedId) {
        return this.schools[i];
      }
    }
    return this.schools.length > 0 ? this.schools[0] : School.of('', '', '');
  }
}
