import { router } from '@kit.ArkUI';
import { Pact } from '../model/Pact';
import { User } from '../model/User';
import { PactStore } from '../viewmodel/PactStore';
import { Api } from '../service/Api';
import { Store } from '../service/Store';
import { AvatarGroup } from '../components/AvatarGroup';
import { StatusTag } from '../components/StatusTag';
import { PrimaryButton } from '../components/PrimaryButton';
import { JoinPayDialog } from '../components/JoinPayDialog';
import { ReviveDialog } from '../components/ReviveDialog';
import { SkeletonList } from '../components/SkeletonList';
import { BackChip } from '../components/BackChip';
import { showToast } from '../utils/Toast';
import { Cycle } from '../service/Cycle';
import { DateUtil } from '../utils/DateUtil';
import { WeatherChip } from '../components/WeatherChip';

interface IdParams {
  pactId: string;
}

@Entry
@Component
struct DetailPage {
  // @StorageLink：从大厅点进来后仍用同一批契约对象
  @StorageLink('pactStore') store: PactStore = new PactStore();
  // @State：当前契约。报名后改的是仓库里的同一对象
  @State pact: Pact = new Pact();
  // @State：加载三态
  @State phase: string = 'loading';
  // @State：防止重复报名
  @State busy: boolean = false;
  @State seatText: string = '0/0';
  @State doneDays: number = 0;
  @StorageLink('dataVersion') @Watch('recount') dataVersion: number = 0;
  private pactId: string = '';
  private payDialog: CustomDialogController = new CustomDialogController({
    builder: JoinPayDialog({ onConfirm: (): void => this.doJoin() }),
    autoCancel: true,
    customStyle: true,
    alignment: DialogAlignment.Center
  });
  private reviveDialog: CustomDialogController = new CustomDialogController({
    builder: ReviveDialog({ onConfirm: (): void => this.doRevive() }),
    autoCancel: true,
    customStyle: true,
    alignment: DialogAlignment.Bottom
  });

  aboutToAppear(): void {
    const raw = router.getParams();
    if (raw !== undefined) {
      const params = raw as IdParams;
      if (params.pactId !== undefined && params.pactId.length > 0) {
        this.pactId = params.pactId;
      }
    }
    const found = this.store.findPact(this.pactId);
    if (found.id.length > 0) {
      this.pact = found;
      this.seatText = `${found.memberCount}/${found.maxMembers}`;
      this.recount();
      this.phase = 'ready';
      this.store.remember(found.id, found.title);
      Store.rememberVisit(found.id, found.title);
      const version = AppStorage.get<number>('dataVersion');
      AppStorage.setOrCreate('dataVersion', (version === undefined ? 0 : version) + 1);
    } else {
      this.phase = 'error';
    }
  }

  onPageShow(): void {
    this.recount();
  }

  build() {
    Column() {
      Row() {
        BackChip()
        Blank()
        WeatherChip()
      }
      .width('100%')
      .height(84)
      .padding({ left: 16, right: 12 })
      .alignItems(VerticalAlign.Center)
      .zIndex(2)
      if (this.phase !== 'ready') {
        SkeletonList()
      } else {
        Scroll() {
          Column() {
            Stack({ alignContent: Alignment.BottomStart }) {
              Column()
                .width('100%')
                .height($r('app.float.cover_height'))
                .linearGradient({
                  angle: 160,
                  colors: [[$r('app.color.accent_soft'), 0], [$r('app.color.paper'), 1]]
                })
              Column() {
                Text($r('app.string.cover_hint'))
                  .fontSize($r('app.float.font_cap'))
                  .fontColor($r('app.color.ink_3'))
                Text(this.pact.checkinDeadline)
                  .fontSize(56)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.ink'))
              }
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 20, bottom: 24 })
            }
            .width('100%')
            Column() {
              Text(this.pact.title)
                .fontSize($r('app.float.font_h1'))
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.ink'))
              Row({ space: 8 }) {
                StatusTag({ status: this.pact.status, result: this.pact.result, stamp: false })
                Text($r('app.string.period_days'))
                  .fontSize($r('app.float.font_cap'))
                  .fontColor($r('app.color.ink_2'))
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor($r('app.color.paper_deep'))
                  .borderRadius($r('app.float.tag_radius'))
              }
              .margin({ top: 8 })
              Row() {
                this.stat(`¥${this.pact.deposit}`, $r('app.string.deposit_word'))
                Column() {
                  Text(this.seatText)
                    .fontSize($r('app.float.font_num'))
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.ink'))
                  Text($r('app.string.joined_short'))
                    .fontSize($r('app.float.font_cap'))
                    .fontColor($r('app.color.ink_3'))
                }
                .layoutWeight(1)
                this.stat('7', $r('app.string.period_short'))
              }
              .width('100%')
              .margin({ top: 16 })
              .padding({ top: 12, bottom: 12 })
              .backgroundColor($r('app.color.surface'))
              .borderRadius(24)
              .border({ width: 1, color: $r('app.color.line') })
              this.progress()
              Text($r('app.string.rules_title'))
                .fontSize($r('app.float.font_sub'))
                .fontColor($r('app.color.ink_2'))
                .margin({ top: 16 })
              Text($r('app.string.rule_1')).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink_2')).margin({ top: 8 })
              Text($r('app.string.rule_2')).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink_2')).margin({ top: 8 })
              Text($r('app.string.rule_3')).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink_2')).margin({ top: 8 })
              Text($r('app.string.members_title'))
                .fontSize($r('app.float.font_sub'))
                .fontColor($r('app.color.ink_2'))
                .margin({ top: 16 })
              AvatarGroup({ users: this.pact.members })
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 16, bottom: 140 })
          }
          .width('100%')
        }
        .layoutWeight(1)
        Column() {
          Text($r('app.string.refund_hint'))
            .fontSize($r('app.float.font_cap'))
            .fontColor($r('app.color.ink_3'))
            .margin({ bottom: 8 })
          PrimaryButton({ label: this.actionLabel(), disabled: this.busy, onTap: (): void => this.onAction() })
          Text('删除这条')
            .fontSize($r('app.float.font_cap'))
            .fontColor($r('app.color.ink_3'))
            .margin({ top: 12 })
            .onClick(() => this.removePact())
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 24 })
        .backgroundColor($r('app.color.surface'))
        .border({ width: { top: 1 }, color: $r('app.color.line') })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.paper'))
  }

  @Builder
  progress() {
    Column() {
      Row() {
        Text($r('app.string.progress_title'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_2'))
        Blank()
        Text(`${this.doneDays}/7`)
          .fontSize($r('app.float.font_sub'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ink'))
      }
      .width('100%')
      Row() {
        ForEach(this.slots(), (index: number) => {
          Column()
            .layoutWeight(1)
            .height(8)
            .borderRadius(4)
            .backgroundColor(index < this.doneDays ? $r('app.color.accent') : $r('app.color.paper_deep'))
            .margin({ left: index === 0 ? 0 : 6 })
        }, (index: number) => `${index}`)
      }
      .width('100%')
      .margin({ top: 10 })
      Text($r('app.string.progress_note'))
        .width('100%')
        .fontSize($r('app.float.font_cap'))
        .fontColor($r('app.color.ink_3'))
        .margin({ top: 8 })
    }
    .width('100%')
    .margin({ top: 16 })
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(24)
    .border({ width: 1, color: $r('app.color.line') })
  }

  @Builder
  stat(value: string, label: Resource) {
    Column() {
      Text(value)
        .fontSize($r('app.float.font_num'))
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.ink'))
      Text(label)
        .fontSize($r('app.float.font_cap'))
        .fontColor($r('app.color.ink_3'))
    }
    .layoutWeight(1)
  }

  private slots(): number[] {
    const out: number[] = [];
    for (let i = 0; i < 7; i++) {
      out.push(i);
    }
    return out;
  }

  private recount(): void {
    const days: number[] = [];
    const id = this.pactId.length > 0 ? this.pactId : this.pact.id;
    for (let i = 0; i < this.store.marks.length; i++) {
      const mark = this.store.marks[i];
      if (mark.pactId !== id) {
        continue;
      }
      if (mark.result !== 'pass' && mark.result !== 'revive' && mark.result !== 'exempt') {
        continue;
      }
      let known = false;
      for (let j = 0; j < days.length; j++) {
        if (days[j] === mark.day) {
          known = true;
        }
      }
      if (!known) {
        days.push(mark.day);
      }
    }
    this.doneDays = days.length > 7 ? 7 : days.length;
  }

  private actionLabel(): Resource {
    if (this.pact.myState === 'joined' || this.pact.myState === 'checked') {
      return $r('app.string.go_checkin');
    }
    if (this.pact.myState === 'missed') {
      return $r('app.string.use_revive');
    }
    if (this.pact.myState === 'revived') {
      return $r('app.string.go_settle');
    }
    return $r('app.string.join_action');
  }

  private onAction(): void {
    if (this.pact.myState === 'none') {
      this.payDialog.open();
      return;
    }
    if (this.pact.myState === 'missed') {
      AppStorage.setOrCreate('remainClock', DateUtil.clock(DateUtil.secondsUntil(this.pact.checkinDeadline)));
      this.reviveDialog.open();
      return;
    }
    if (this.pact.myState === 'revived') {
      router.pushUrl({ url: 'pages/SettlePage', params: { mode: 'revived', pactId: this.pact.id } });
      return;
    }
    router.pushUrl({ url: 'pages/CheckinPage', params: { pactId: this.pact.id } });
  }

  private removePact(): void {
    const id = this.pact.id;
    const next: Pact[] = [];
    for (let i = 0; i < this.store.items.length; i++) {
      if (this.store.items[i].id !== id) {
        next.push(this.store.items[i]);
      }
    }
    this.store.items = next;
    Api.push('pact-delete.json', `{"id":"${id}"}`);
    router.back();
  }

  private doJoin(): void {
    if (this.busy || this.pact.myState !== 'none') {
      return;
    }
    if (Cycle.vigorous(this.pact.type) && Cycle.blocksSport()) {
      showToast($r('app.string.sport_blocked'));
      this.busy = false;
      return;
    }
    const live = this.store.findPact(this.pact.id);
    if (live.id.length === 0) {
      return;
    }
    this.busy = true;
    live.myState = 'joined';
    live.memberCount = live.memberCount + 1;
    const people: User[] = [];
    let seen = false;
    for (let i = 0; i < live.members.length; i++) {
      people.push(live.members[i]);
      if (live.members[i].id === 'u1') {
        seen = true;
      }
    }
    if (!seen) {
      const nick = AppStorage.get<string>('nickname');
      const name = nick === undefined || nick.length === 0 ? '我' : nick;
      people.push(User.of('u1', name, live.schoolId, 80));
    }
    live.members = people;
    this.pact = live;
    this.seatText = `${live.memberCount}/${live.maxMembers}`;
    const next: Pact[] = [];
    for (let i = 0; i < this.store.items.length; i++) {
      next.push(this.store.items[i]);
    }
    this.store.items = next;
    this.store.dirty = true;
    Store.savePact(live);
    const version = AppStorage.get<number>('dataVersion');
    AppStorage.setOrCreate('dataVersion', (version === undefined ? 0 : version) + 1);
    Api.push('join.json', `{"id":"${live.id}","memberCount":${live.memberCount}}`);
    showToast($r('app.string.join_ok'));
    this.busy = false;
  }

  private doRevive(): void {
    this.pact.myState = 'revived';
    this.pact.result = '';
    this.store.dirty = true;
    this.store.note(this.pact.id, 7, 'revive');
    Store.addCheckin(this.pact.id, 7, 'revive');
    Store.savePact(this.pact);
    Api.ping('revive.json', `{"id":"${this.pact.id}"}`);
    showToast($r('app.string.revive_ok'));
    router.pushUrl({ url: 'pages/SettlePage', params: { mode: 'revived', pactId: this.pact.id } });
  }
}
