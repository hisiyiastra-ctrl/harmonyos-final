import { router } from '@kit.ArkUI';
import { Checkin } from '../model/Checkin';
import { LocalFav, LocalVisit, PactStore } from '../viewmodel/PactStore';
import { SavedPact, SavedPost, SavedVisit, Store } from '../service/Store';
import { ScoreBook } from '../service/Score';
import { showToast } from '../utils/Toast';
import { BodyProfile } from '../components/BodyProfile';
import { WeatherChip } from '../components/WeatherChip';

@Component
export struct MineContent {
  @StorageLink('nickname') nickname: string = '';
  @StorageLink('schoolName') schoolName: string = '';
  @StorageLink('pactStore') store: PactStore = new PactStore();
  // @State：四个数字格
  @State joined: number = 0;
  @State passed: number = 0;
  @State failed: number = 0;
  @State favCount: number = 0;
  @State pacts: SavedPact[] = [];
  @State favs: SavedPost[] = [];
  @State diskVisits: SavedVisit[] = [];
  @State openPane: string = '';
  @StorageLink('dataVersion') @Watch('onData') dataVersion: number = 0;
  onOpenStats: () => void = () => {};

  aboutToAppear(): void {
    this.reload();
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Blank()
          WeatherChip()
        }
        .width('100%')
        .margin({ top: 8 })
        Row() {
          Text(this.initial())
            .width(64)
            .height(64)
            .textAlign(TextAlign.Center)
            .fontSize($r('app.float.font_h2'))
            .fontColor($r('app.color.ink'))
            .backgroundColor($r('app.color.sun_soft'))
            .borderRadius(32)
          Column() {
            Text(this.nickname)
              .fontSize($r('app.float.font_h2'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.ink'))
            Text(this.schoolName)
              .fontSize($r('app.float.font_sub'))
              .fontColor($r('app.color.ink_2'))
              .margin({ top: 4 })
            Text($r('app.string.credit_word'))
              .fontSize($r('app.float.font_cap'))
              .fontColor($r('app.color.gold'))
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })
        }
        .width('100%')
        .margin({ top: 16 })
        Column() {
          BodyProfile()
        }
        .width('100%')
        .margin({ top: 16 })
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius($r('app.float.card_radius'))
        .border({ width: 1, color: $r('app.color.line') })
        Row() {
          this.cell($r('app.string.stat_join'), this.joined)
          this.cell($r('app.string.stat_pass'), this.passed)
          this.cell($r('app.string.stat_fail'), this.failed)
          this.cell($r('app.string.stat_fav'), this.favCount)
        }
        .width('100%')
        .margin({ top: 16 })
        .padding(12)
        .backgroundColor($r('app.color.surface'))
        .borderRadius($r('app.float.card_radius'))
        .border({ width: 1, color: $r('app.color.line') })
        this.menu($r('app.string.menu_stats'), (): void => this.onOpenStats())
        this.menu($r('app.string.menu_pacts'), (): void => this.toggle('pacts'))
        if (this.openPane === 'pacts') {
          this.pactList()
        }
        this.menu($r('app.string.menu_fav'), (): void => this.toggle('fav'))
        if (this.openPane === 'fav') {
          this.favList()
        }
        this.menu($r('app.string.menu_history'), (): void => this.toggle('history'))
        if (this.openPane === 'history') {
          this.historyList()
        }
        Text($r('app.string.menu_logout'))
          .fontSize($r('app.float.font_body'))
          .fontColor($r('app.color.danger'))
          .margin({ top: 24, bottom: 120 })
          .onClick(() => this.logout())
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.paper'))
  }

  @Builder
  cell(label: Resource, value: number) {
    Column() {
      Text(`${value}`)
        .fontSize($r('app.float.font_num'))
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.ink'))
      Text(label)
        .fontSize($r('app.float.font_cap'))
        .fontColor($r('app.color.ink_3'))
    }
    .layoutWeight(1)
  }

  @Builder
  pactList() {
    Column() {
      if (this.pacts.length === 0) {
        Text($r('app.string.no_pact_mine'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_3'))
          .width('100%')
          .padding(16)
      }
      ForEach(this.pacts, (item: SavedPact) => {
        Text(item.title)
          .fontSize($r('app.float.font_body'))
          .fontColor($r('app.color.ink'))
          .width('100%')
          .height(48)
          .padding({ left: 16, right: 16 })
          .onClick(() => this.openPact(item.pactId))
      }, (item: SavedPact) => item.pactId)
    }
    .width('100%')
    .margin({ top: 8 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius($r('app.float.btn_radius'))
    .border({ width: 1, color: $r('app.color.line') })
  }

  @Builder
  favList() {
    Column() {
      if (this.favs.length === 0) {
        Text($r('app.string.no_fav'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_3'))
          .width('100%')
          .padding(16)
      }
      ForEach(this.favs, (item: SavedPost) => {
        Column() {
          Text(item.title)
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.ink'))
            .width('100%')
            .maxLines(2)
          Text($r('app.string.fav_open'))
            .fontSize($r('app.float.font_cap'))
            .fontColor($r('app.color.accent'))
            .margin({ top: 4 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .onClick(() => this.openPact(this.pactOfFav(item)))
      }, (item: SavedPost) => item.postId)
    }
    .width('100%')
    .margin({ top: 8 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius($r('app.float.btn_radius'))
    .border({ width: 1, color: $r('app.color.line') })
  }

  @Builder
  historyList() {
    Column() {
      if (this.shownVisits().length === 0) {
        Text($r('app.string.history_empty'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_3'))
          .width('100%')
          .padding(16)
      }
      ForEach(this.shownVisits(), (item: LocalVisit) => {
        Column() {
          Text(item.title.length > 0 ? item.title : '未命名活动')
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.ink'))
            .width('100%')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.when(item.at))
            .fontSize($r('app.float.font_cap'))
            .fontColor($r('app.color.ink_3'))
            .margin({ top: 4 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .onClick(() => this.openPact(item.pactId))
      }, (item: LocalVisit) => `${item.pactId}#${item.at}`)
      if (this.shownVisits().length > 0) {
        Text($r('app.string.history_clear'))
          .fontSize($r('app.float.font_cap'))
          .fontColor($r('app.color.ink_3'))
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 8, bottom: 12 })
          .onClick(() => this.clearHistory())
      }
    }
    .width('100%')
    .margin({ top: 8 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius($r('app.float.btn_radius'))
    .border({ width: 1, color: $r('app.color.line') })
  }

  @Builder
  menu(label: Resource, action: () => void) {
    Row() {
      Text(label)
        .fontSize($r('app.float.font_body'))
        .fontColor($r('app.color.ink'))
      Blank()
      Text('>')
        .fontColor($r('app.color.ink_3'))
    }
    .width('100%')
    .height(56)
    .margin({ top: 12 })
    .padding({ left: 16, right: 16 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius($r('app.float.btn_radius'))
    .border({ width: 1, color: $r('app.color.line') })
    .onClick(() => action())
  }

  private initial(): string {
    if (this.nickname.length === 0) {
      return '';
    }
    return this.nickname.substring(0, 1);
  }

  private onData(): void {
    this.reload();
  }

  private toggle(name: string): void {
    this.openPane = this.openPane === name ? '' : name;
    this.reload();
  }

  private reload(): void {
    if (this.dataVersion < 0) {
      return;
    }
    Store.myPacts().then((saved: SavedPact[]) => {
      Store.everyCheckin().then((checks: Checkin[]) => {
        const score = ScoreBook.calc(this.store.items, saved, checks, this.store.marks);
        this.pacts = score.rows;
        this.joined = score.joined;
        this.passed = score.passed;
        this.failed = score.failed;
      });
    });
    Store.favs().then((rows: SavedPost[]) => {
      const merged: SavedPost[] = [];
      for (let i = 0; i < rows.length; i++) {
        merged.push(rows[i]);
      }
      const local: LocalFav[] = this.store.favs;
      for (let i = 0; i < local.length; i++) {
        let known = false;
        for (let j = 0; j < merged.length; j++) {
          if (merged[j].postId === local[i].postId) {
            known = true;
            if (merged[j].pactId.length === 0) {
              merged[j].pactId = local[i].pactId;
            }
          }
        }
        if (!known) {
          const row = new SavedPost();
          row.postId = local[i].postId;
          row.title = local[i].title;
          row.pactId = local[i].pactId;
          row.savedAt = local[i].savedAt;
          merged.push(row);
        }
      }
      this.favs = merged;
      this.favCount = merged.length;
    });
    Store.visits().then((rows: SavedVisit[]) => {
      this.diskVisits = rows;
    });
  }

  private shownVisits(): LocalVisit[] {
    const out: LocalVisit[] = [];
    const seen: string[] = [];
    for (let i = 0; i < this.store.visits.length; i++) {
      const row = this.store.visits[i];
      if (this.seenAt(seen, row.pactId)) {
        continue;
      }
      seen.push(row.pactId);
      out.push(row);
    }
    for (let i = 0; i < this.diskVisits.length; i++) {
      const disk = this.diskVisits[i];
      if (this.seenAt(seen, disk.pactId) || out.length >= 20) {
        continue;
      }
      seen.push(disk.pactId);
      const row = new LocalVisit();
      row.pactId = disk.pactId;
      row.title = disk.title;
      row.at = disk.at;
      out.push(row);
    }
    return out;
  }

  private seenAt(seen: string[], id: string): boolean {
    for (let i = 0; i < seen.length; i++) {
      if (seen[i] === id) {
        return true;
      }
    }
    return false;
  }

  private when(at: number): string {
    if (at <= 0) {
      return '刚刚看过';
    }
    const diff = Date.now() - at;
    if (diff < 60000) {
      return '刚刚看过';
    }
    if (diff < 3600000) {
      return `${Math.floor(diff / 60000)} 分钟前看过`;
    }
    const day = new Date(at);
    const now = new Date();
    const hm = `${this.pad(day.getHours())}:${this.pad(day.getMinutes())}`;
    if (day.getFullYear() === now.getFullYear() && day.getMonth() === now.getMonth() && day.getDate() === now.getDate()) {
      return `今天 ${hm} 看过`;
    }
    return `${day.getMonth() + 1}月${day.getDate()}日 ${hm} 看过`;
  }

  private pad(n: number): string {
    if (n < 10) {
      return `0${n}`;
    }
    return `${n}`;
  }

  private clearHistory(): void {
    this.store.clearVisits();
    this.diskVisits = [];
    Store.clearVisits();
  }

  private pactOfFav(item: SavedPost): string {
    if (item.pactId.length > 0) {
      return item.pactId;
    }
    for (let i = 0; i < this.store.posts.length; i++) {
      if (this.store.posts[i].id === item.postId && this.store.posts[i].pactId.length > 0) {
        return this.store.posts[i].pactId;
      }
    }
    if (item.title.indexOf('7:14') >= 0) {
      return 'p1';
    }
    if (item.title.indexOf('咖啡') >= 0) {
      return 'p4';
    }
    if (item.title.indexOf('拿铁') >= 0) {
      return 'p2';
    }
    if (item.title.indexOf('晨读') >= 0) {
      return 'p5';
    }
    return '';
  }

  private openPact(pactId: string): void {
    if (pactId.length === 0 || this.store.findPact(pactId).id.length === 0) {
      showToast($r('app.string.fav_no_pact'));
      return;
    }
    router.pushUrl({ url: 'pages/DetailPage', params: { pactId: pactId } });
  }

  private logout(): void {
    AppStorage.set('token', '');
    AppStorage.set('userId', '');
    AppStorage.set('schoolId', '');
    AppStorage.set('schoolName', '');
    AppStorage.set('nickname', '');
    AppStorage.set('gender', '');
    AppStorage.set('periodStart', 0);
    AppStorage.set('periodEnd', 0);
    AppStorage.set('blockSport', true);
    AppStorage.set('stayActive', false);
    AppStorage.set('proofUri', '');
    showToast($r('app.string.logout_ok'));
    router.replaceUrl({ url: 'pages/LoginPage' });
  }
}
