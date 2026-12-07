import { router } from '@kit.ArkUI';
import { Pact } from '../model/Pact';
import { PactStore } from '../viewmodel/PactStore';
import { Checkin } from '../model/Checkin';
import { Api } from '../service/Api';
import { Store } from '../service/Store';
import { CountdownRing } from '../components/CountdownRing';
import { CheckinCalendar } from '../components/CheckinCalendar';
import { PrimaryButton } from '../components/PrimaryButton';
import { ReviveDialog } from '../components/ReviveDialog';
import { DateUtil } from '../utils/DateUtil';
import { BackChip } from '../components/BackChip';
import { showToast } from '../utils/Toast';
import { WeatherChip } from '../components/WeatherChip';
import { Cycle } from '../service/Cycle';

interface IdParams {
  pactId: string;
}

@Entry
@Component
struct CheckinPage {
  @StorageLink('pactStore') store: PactStore = new PactStore();
  // @State：当前契约
  @State pact: Pact = new Pact();
  // @State：剩余秒，每秒减 1，驱动圆环
  @State remain: number = 0;
  // @State：进入页面时的总秒数
  @State total: number = 1;
  // @State：已落库的天数
  @State done: number = 0;
  @State rows: Checkin[] = [];
  @State busy: boolean = false;
  private pactId: string = '';
  private timer: number = -1;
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
    }
    const seconds = DateUtil.secondsUntil(this.pact.checkinDeadline);
    this.total = seconds > 0 ? seconds : 1;
    this.remain = seconds;
    this.timer = setInterval(() => {
      if (this.remain > 0) {
        this.remain -= 1;
      }
    }, 1000);
    this.loadRows();
  }

  aboutToDisappear(): void {
    if (this.timer >= 0) {
      clearInterval(this.timer);
    }
  }

  build() {
    Column() {
      Row() {
        BackChip()
          .margin({ right: 8 })
        Blank()
        Text(`${new Date().getMonth() + 1}`)
          .fontColor($r('app.color.ink'))
        Text($r('app.string.month_suffix'))
          .fontColor($r('app.color.ink'))
        Text(`${new Date().getDate()}`)
          .fontColor($r('app.color.ink'))
        Text($r('app.string.date_suffix'))
          .fontColor($r('app.color.ink'))
        Text(this.week())
          .fontColor($r('app.color.ink_2'))
          .margin({ left: 8 })
      }
      .width('100%')
      .height(72)
      .alignItems(VerticalAlign.Center)
      .zIndex(2)
      .padding({ left: 16, right: 20 })
      Row() {
        Blank()
        WeatherChip()
      }
      .width('100%')
      .padding({ right: 16 })
      Row() {
        Text($r('app.string.day_prefix')).fontColor($r('app.color.ink_2')).fontSize($r('app.float.font_sub'))
        Text(` ${this.today()} `).fontColor($r('app.color.ink')).fontSize($r('app.float.font_sub'))
        Text($r('app.string.day_mid')).fontColor($r('app.color.ink_2')).fontSize($r('app.float.font_sub'))
        Text(' 7 ').fontColor($r('app.color.ink')).fontSize($r('app.float.font_sub'))
        Text($r('app.string.day_suffix')).fontColor($r('app.color.ink_2')).fontSize($r('app.float.font_sub'))
      }
      .margin({ top: 16 })
      CountdownRing({ remain: this.remain, total: this.total })
        .margin({ top: 24 })
      Row() {
        Text($r('app.string.day_prefix')).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink_2'))
        Text(` ${this.done} `).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink'))
        Text($r('app.string.checked_mid')).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink_2'))
        Text(` ¥${this.pact.deposit}`).fontSize($r('app.float.font_sub')).fontColor($r('app.color.ink'))
      }
      .margin({ top: 16 })
      CheckinCalendar({ done: this.done, today: this.today() })
        .margin({ top: 24, left: 20, right: 20 })
      PrimaryButton({
        label: this.doneToday() ? $r('app.string.checkin_done') : (this.waived() ? $r('app.string.checkin_exempt') : $r('app.string.checkin_now')),
        disabled: this.doneToday() || this.busy,
        onTap: (): void => {
          if (this.waived()) {
            this.waive();
          } else {
            this.checkin();
          }
        }
      })
        .margin({ top: 32, left: 20, right: 20 })
      if (this.remain <= 10) {
        Text($r('app.string.use_revive'))
          .fontColor($r('app.color.danger'))
          .margin({ top: 12 })
          .onClick(() => {
            AppStorage.setOrCreate('remainClock', DateUtil.clock(this.remain));
            this.reviveDialog.open();
          })
      }
      Text($r('app.string.checkin_local'))
        .fontSize($r('app.float.font_cap'))
        .fontColor($r('app.color.ink_3'))
        .margin({ top: 12 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.paper'))
    .alignItems(HorizontalAlign.Center)
  }

  private week(): Resource {
    const day = new Date().getDay();
    if (day === 1) return $r('app.string.week_1');
    if (day === 2) return $r('app.string.week_2');
    if (day === 3) return $r('app.string.week_3');
    if (day === 4) return $r('app.string.week_4');
    if (day === 5) return $r('app.string.week_5');
    if (day === 6) return $r('app.string.week_6');
    return $r('app.string.week_0');
  }

  private today(): number {
    const next = this.done + 1;
    if (next > 7) {
      return 7;
    }
    return next;
  }

  private doneToday(): boolean {
    const now = new Date();
    const key = `${now.getFullYear()}-${now.getMonth()}-${now.getDate()}`;
    for (let i = 0; i < this.rows.length; i++) {
      const at = new Date(this.rows[i].at);
      const rowKey = `${at.getFullYear()}-${at.getMonth()}-${at.getDate()}`;
      if (rowKey === key && (this.rows[i].result === 'pass' || this.rows[i].result === 'exempt')) {
        return true;
      }
    }
    return false;
  }

  private loadRows(): void {
    Store.checkins(this.pactId).then((list: Checkin[]) => {
      const merged: Checkin[] = [];
      for (let i = 0; i < list.length; i++) {
        merged.push(list[i]);
      }
      for (let i = 0; i < this.store.marks.length; i++) {
        const mark = this.store.marks[i];
        if (mark.pactId !== this.pactId) {
          continue;
        }
        let known = false;
        for (let j = 0; j < merged.length; j++) {
          if (merged[j].day === mark.day && merged[j].result === mark.result) {
            known = true;
          }
        }
        if (!known) {
          const row = new Checkin();
          row.id = `local-${mark.at}`;
          row.pactId = mark.pactId;
          row.day = mark.day;
          row.at = mark.at;
          row.result = mark.result;
          merged.push(row);
        }
      }
      this.rows = merged;
      this.done = merged.length > 7 ? 7 : merged.length;
    });
  }

  private bump(): void {
    const version = AppStorage.get<number>('dataVersion');
    AppStorage.setOrCreate('dataVersion', (version === undefined ? 0 : version) + 1);
  }

  private waived(): boolean {
    if (Cycle.exemptsToday()) {
      return true;
    }
    return Cycle.vigorous(this.pact.type) && Cycle.blocksSport();
  }

  private waive(): void {
    if (this.doneToday() || this.busy) {
      showToast($r('app.string.checkin_repeat'));
      return;
    }
    this.busy = true;
    const day = this.done + 1;
    this.store.note(this.pactId, day, 'exempt');
    Store.addCheckin(this.pactId, day, 'exempt').then(() => {
      this.pact.myState = 'checked';
      this.store.dirty = true;
      Store.savePact(this.pact);
      showToast($r('app.string.exempt_ok'));
      this.busy = false;
      this.bump();
      this.loadRows();
    });
  }

  private checkin(): void {
    if (this.doneToday() || this.busy) {
      showToast($r('app.string.checkin_repeat'));
      return;
    }
    this.busy = true;
    const day = this.done + 1;
    this.store.note(this.pactId, day, 'pass');
    Store.addCheckin(this.pactId, day, 'pass').then(() => {
      this.pact.myState = 'checked';
      this.store.dirty = true;
      Store.savePact(this.pact);
      Api.ping('checkin.json', `{"id":"${this.pactId}"}`);
      showToast($r('app.string.checkin_ok'));
      this.busy = false;
      this.bump();
      this.loadRows();
    });
  }

  private doRevive(): void {
    this.pact.myState = 'revived';
    this.store.note(this.pactId, this.today(), 'revive');
    Store.addCheckin(this.pactId, this.today(), 'revive');
    Store.savePact(this.pact);
    this.bump();
    Api.ping('revive.json', `{"id":"${this.pactId}"}`);
    router.pushUrl({ url: 'pages/SettlePage', params: { mode: 'revived', pactId: this.pactId } });
  }
}
