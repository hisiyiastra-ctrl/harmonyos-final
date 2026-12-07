import { router } from '@kit.ArkUI';
import { Pact } from '../model/Pact';
import { User } from '../model/User';
import { PactStore } from '../viewmodel/PactStore';
import { Api } from '../service/Api';
import { Store } from '../service/Store';
import { PrimaryButton } from '../components/PrimaryButton';
import { BackChip } from '../components/BackChip';
import { WeatherChip } from '../components/WeatherChip';
import { showToast } from '../utils/Toast';
import { Cycle } from '../service/Cycle';

@Entry
@Component
struct PublishPage {
  @StorageLink('schoolId') schoolId: string = '';
  @StorageLink('nickname') nickname: string = '';
  @StorageLink('pactStore') store: PactStore = new PactStore();
  // @State：标题
  @State title: string = '';
  // @State：类型，和胶囊双向只用本页状态
  @State type: string = 'morning';
  // @State：截止时间
  @State deadline: string = '07:15';
  // @State：保证金档位
  @State deposit: number = 20;
  // @State：人数档位
  @State members: number = 8;
  // @State：开始日期
  @State start: Date = new Date();
  @State titleError: boolean = false;
  @State timeError: boolean = false;
  @State busy: boolean = false;

  build() {
    Scroll() {
      Column() {
        Row() {
          BackChip()
          Blank()
          WeatherChip()
        }
        .width('100%')
        .height(80)
        .padding({ right: 12 })
        .alignItems(VerticalAlign.Center)
        .zIndex(2)
        Text($r('app.string.publish_title'))
          .fontSize($r('app.float.font_h1'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ink'))
          .width('100%')
          .margin({ top: 12 })
        Text($r('app.string.field_title')).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink_2')).width('100%').margin({ top: 20 })
        TextInput({ text: this.title, placeholder: $r('app.string.title_hint') })
          .height($r('app.float.input_height'))
          .backgroundColor($r('app.color.surface'))
          .borderRadius($r('app.float.btn_radius'))
          .border({ width: 1, color: this.titleError ? $r('app.color.danger') : $r('app.color.line') })
          .margin({ top: 8 })
          .onChange((value: string) => {
            this.title = value;
            this.titleError = false;
          })
        if (this.titleError) {
          Text($r('app.string.err_title')).fontSize(12).fontColor($r('app.color.danger')).width('100%').margin({ top: 4 })
        }
        Text($r('app.string.field_type')).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink_2')).width('100%').margin({ top: 20 })
        Row({ space: 8 }) {
          this.choice(this.type === 'morning', $r('app.string.type_morning'), (): void => { this.type = 'morning'; })
          this.choice(this.type === 'study', $r('app.string.type_study'), (): void => { this.type = 'study'; })
          this.choice(this.type === 'run', $r('app.string.type_run'), (): void => { this.type = 'run'; })
          this.choice(this.type === 'exam', $r('app.string.type_exam'), (): void => { this.type = 'exam'; })
        }
        .margin({ top: 8 })
        Text($r('app.string.field_date')).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink_2')).width('100%').margin({ top: 20 })
        DatePicker({ selected: this.start })
          .onDateChange((value: Date) => {
            this.start = value;
          })
          .margin({ top: 8 })
        Text($r('app.string.field_deadline')).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink_2')).width('100%').margin({ top: 8 })
        TextInput({ text: this.deadline, placeholder: $r('app.string.deadline_hint') })
          .height($r('app.float.input_height'))
          .backgroundColor($r('app.color.surface'))
          .borderRadius($r('app.float.btn_radius'))
          .border({ width: 1, color: this.timeError ? $r('app.color.danger') : $r('app.color.line') })
          .margin({ top: 8 })
          .onChange((value: string) => {
            this.deadline = value;
            this.timeError = false;
          })
        if (this.timeError) {
          Text($r('app.string.err_deadline')).fontSize(12).fontColor($r('app.color.danger')).width('100%').margin({ top: 4 })
        }
        Text($r('app.string.field_deposit')).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink_2')).width('100%').margin({ top: 20 })
        Row({ space: 8 }) {
          this.money(10)
          this.money(20)
          this.money(30)
          this.money(50)
        }
        .margin({ top: 8 })
        Text($r('app.string.field_members')).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink_2')).width('100%').margin({ top: 20 })
        Row({ space: 8 }) {
          this.count(4)
          this.count(6)
          this.count(8)
          this.count(10)
        }
        .margin({ top: 8 })
        PrimaryButton({
          label: $r('app.string.publish_action'),
          disabled: this.busy,
          onTap: (): void => this.publish()
        })
          .margin({ top: 32, bottom: 40 })
      }
      .padding({ left: 20, right: 20, top: 12 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.paper'))
  }

  @Builder
  choice(on: boolean, label: Resource, action: () => void) {
    Text(label)
      .fontSize($r('app.float.font_sub'))
      .fontColor(on ? $r('app.color.surface') : $r('app.color.ink_2'))
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .borderRadius($r('app.float.pill_radius'))
      .backgroundColor(on ? $r('app.color.ink') : $r('app.color.surface'))
      .border({ width: 1, color: on ? $r('app.color.ink') : $r('app.color.line') })
      .onClick(() => action())
  }

  @Builder
  money(value: number) {
    Text(`¥${value}`)
      .fontSize($r('app.float.font_sub'))
      .fontColor(this.deposit === value ? $r('app.color.accent') : $r('app.color.ink_2'))
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .borderRadius($r('app.float.pill_radius'))
      .backgroundColor(this.deposit === value ? $r('app.color.accent_soft') : $r('app.color.surface'))
      .border({ width: 1, color: this.deposit === value ? $r('app.color.accent') : $r('app.color.line') })
      .onClick(() => {
        this.deposit = value;
      })
  }

  @Builder
  count(value: number) {
    Text(`${value}`)
      .fontSize($r('app.float.font_sub'))
      .fontColor(this.members === value ? $r('app.color.accent') : $r('app.color.ink_2'))
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .borderRadius($r('app.float.pill_radius'))
      .backgroundColor(this.members === value ? $r('app.color.accent_soft') : $r('app.color.surface'))
      .border({ width: 1, color: this.members === value ? $r('app.color.accent') : $r('app.color.line') })
      .onClick(() => {
        this.members = value;
      })
  }

  private publish(): void {
    const name = this.title.trim();
    this.titleError = name.length === 0 || name.length > 14;
    this.timeError = !/^\d{2}:\d{2}$/.test(this.deadline);
    if (this.titleError || this.timeError || this.busy) {
      return;
    }
    if (Cycle.vigorous(this.type) && Cycle.blocksSport()) {
      showToast($r('app.string.sport_blocked'));
      return;
    }
    this.busy = true;
    const pact = new Pact();
    pact.id = `local-${Date.now()}`;
    pact.schoolId = this.schoolId;
    pact.title = name;
    pact.type = this.type;
    pact.deposit = this.deposit;
    pact.maxMembers = this.members;
    pact.memberCount = 1;
    pact.status = 'recruiting';
    pact.myState = 'joined';
    pact.checkinDeadline = this.deadline;
    pact.startAt = this.start.getTime();
    pact.endAt = this.start.getTime() + 6 * 86400000;
    pact.creator = User.of('u1', this.nickname, this.schoolId, 80);
    const members: User[] = [];
    members.push(pact.creator);
    pact.members = members;
    const next: Pact[] = [];
    next.push(pact);
    for (let i = 0; i < this.store.items.length; i++) {
      next.push(this.store.items[i]);
    }
    this.store.items = next;
    this.store.dirty = true;
    Store.savePact(pact);
    Api.ping('pacts.json', '{"action":"create"}');
    showToast($r('app.string.publish_ok'));
    const version = AppStorage.get<number>('dataVersion');
    AppStorage.set('dataVersion', (version === undefined ? 0 : version) + 1);
    this.busy = false;
    router.back();
  }
}
// 发布出去的契约写上当前学校。
// 经期限制剧烈运动时，这一页会拦住。
