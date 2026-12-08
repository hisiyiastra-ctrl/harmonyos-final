import { Checkin } from '../model/Checkin';
import { RankItem } from '../model/RankItem';
import { PactStore } from '../viewmodel/PactStore';
import { MockData } from '../service/MockData';
import { SavedPact, Store } from '../service/Store';
import { ScoreBook } from '../service/Score';
import { Api } from '../service/Api';
import { BackChip } from '../components/BackChip';
import { WeatherChip } from '../components/WeatherChip';

@Entry
@Component
struct StatsPage {
  @StorageLink('schoolId') schoolId: string = '';
  @StorageLink('pactStore') store: PactStore = new PactStore();
  @StorageLink('dataVersion') @Watch('refresh') dataVersion: number = 0;
  // @State：履约率 0-100，按已打卡天数 / 应打卡天数
  @State rate: number = 0;
  @State joined: number = 0;
  @State streak: number = 0;
  @State spent: number = 0;
  @State ranks: RankItem[] = [];

  aboutToAppear(): void {
    this.ranks = MockData.ranks(this.schoolId);
    Api.ping('stats.json', '');
    this.refresh();
  }

  private refresh(): void {
    if (this.dataVersion < 0) {
      return;
    }
    Store.myPacts().then((saved: SavedPact[]) => {
      Store.everyCheckin().then((checks: Checkin[]) => {
        const score = ScoreBook.calc(this.store.items, saved, checks, this.store.marks);
        this.joined = score.joined;
        this.streak = score.streak;
        this.spent = score.spent;
        this.rate = score.rate;
      });
    });
  }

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
        Text($r('app.string.stats_title'))
          .fontSize($r('app.float.font_h1'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ink'))
          .width('100%')
          .margin({ top: 12 })
        Row() {
          Stack({ alignContent: Alignment.Center }) {
            Progress({ value: this.rate, total: 100, type: ProgressType.Ring })
              .width(120)
              .height(120)
              .color($r('app.color.accent'))
              .style({ strokeWidth: 8 })
            Column() {
              Row() {
                Text(`${this.rate}`)
                  .fontSize($r('app.float.font_num'))
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.ink'))
                Text('%')
                  .fontSize($r('app.float.font_cap'))
                  .fontColor($r('app.color.ink_2'))
                  .margin({ left: 2, bottom: 4 })
              }
              .alignItems(VerticalAlign.Bottom)
              Text($r('app.string.rate_label'))
                .fontSize($r('app.float.font_cap'))
                .fontColor($r('app.color.ink_3'))
            }
          }
          Column({ space: 8 }) {
            Text(`${this.joined}`).fontSize($r('app.float.font_h2')).fontWeight(FontWeight.Bold).fontColor($r('app.color.ink'))
            Text($r('app.string.stat_join')).fontSize($r('app.float.font_cap')).fontColor($r('app.color.ink_3'))
            Text(`${this.streak}`).fontSize($r('app.float.font_h2')).fontWeight(FontWeight.Bold).fontColor($r('app.color.ink'))
            Text($r('app.string.stat_streak')).fontSize($r('app.float.font_cap')).fontColor($r('app.color.ink_3'))
            Text(`¥${this.spent}`).fontSize($r('app.float.font_h2')).fontWeight(FontWeight.Bold).fontColor($r('app.color.ink'))
            Text($r('app.string.stat_spent')).fontSize($r('app.float.font_cap')).fontColor($r('app.color.ink_3'))
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 24 })
        }
        .width('100%')
        .padding(16)
        .margin({ top: 16 })
        .backgroundColor($r('app.color.surface'))
        .borderRadius($r('app.float.card_radius'))
        .border({ width: 1, color: $r('app.color.line') })
        Text($r('app.string.rank_title'))
          .fontSize($r('app.float.font_h2'))
          .fontColor($r('app.color.ink'))
          .width('100%')
          .margin({ top: 24 })
        ForEach(this.ranks, (item: RankItem, index: number) => {
          Row() {
            Text(`${index + 1}`)
              .width(24)
              .fontColor($r('app.color.ink_2'))
            Text(item.nickname.substring(0, 1))
              .width(32)
              .height(32)
              .textAlign(TextAlign.Center)
              .borderRadius(16)
              .backgroundColor($r('app.color.paper_deep'))
              .fontColor($r('app.color.ink_2'))
            Text(item.nickname)
              .fontColor($r('app.color.ink'))
              .margin({ left: 8 })
              .width(72)
            Stack({ alignContent: Alignment.Start }) {
              Row().width('100%').height(8).borderRadius(4).backgroundColor($r('app.color.paper_deep'))
              Row().width(`${item.rate}%`).height(8).borderRadius(4).backgroundColor($r('app.color.accent'))
            }
            .layoutWeight(1)
            .margin({ left: 8 })
            Text(`${item.rate}`)
              .fontColor($r('app.color.ink'))
              .margin({ left: 8 })
          }
          .width('100%')
          .height(52)
          .margin({ top: 4 })
        }, (item: RankItem) => item.nickname)
      }
      .padding({ left: 20, right: 20, top: 12, bottom: 40 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.paper'))
  }
}
