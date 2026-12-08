import { router } from '@kit.ArkUI';
import { Pact } from '../model/Pact';
import { Post } from '../model/Post';
import { School } from '../model/School';
import { PactStore } from '../viewmodel/PactStore';
import { Api, Bundle } from '../service/Api';
import { MockData } from '../service/MockData';
import { HallContent } from './HallPage';
import { SquareContent } from './SquarePage';
import { MineContent } from './MinePage';
import { PactCard } from '../components/PactCard';
import { SectionTitle } from '../components/SectionTitle';
import { SchoolPicker } from '../components/SchoolPicker';
import { SkeletonList } from '../components/SkeletonList';
import { showToast } from '../utils/Toast';
import { WeatherChip } from '../components/WeatherChip';
import { EmptyView } from '../components/EmptyView';
import { Campus } from '../service/Campus';
import { NextUp } from '../service/NextUp';

@Entry
@Component
struct HomePage {
  // @StorageLink：底部导航，结算页可以把人送回广场
  @StorageLink('homeTab') homeTab: number = 0;
  // @StorageLink：冷启动后的学校
  @StorageLink('schoolId') schoolId: string = '';
  @StorageLink('schoolName') schoolName: string = '';
  @StorageLink('nickname') nickname: string = '';
  @StorageLink('pactStore') store: PactStore = new PactStore();
  @StorageLink('dataVersion') dataVersion: number = 0;
  // @Provide：学校名传给子组件，不用每一层手写参数
  @Provide('campusName') campusName: string = '';
  // @State：搜索关键字，和大厅双向绑定
  @State keyword: string = '';
  // @State：选校弹层
  @State sheet: boolean = false;
  // @State：弹层里选中的学校，变了就换整份本校数据
  @State @Watch('onPick') pickId: string = '';
  @State schoolKeyword: string = '';
  @State schoolQuery: string = '';
  @State schools: School[] = [];
  // @State：页面进入淡入
  @State entered: boolean = false;
  @State plusDown: boolean = false;

  aboutToAppear(): void {
    this.schools = MockData.schools();
    this.campusName = this.schoolName;
    this.pickId = this.schoolId;
    this.syncCity();
    if (!this.store.loaded) {
      this.load();
    }
    setTimeout(() => {
      this.entered = true;
    }, 40);
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        if (this.homeTab === 0) {
          this.homeFeed()
        } else if (this.homeTab === 1) {
          HallContent({ keyword: $keyword })
        } else if (this.homeTab === 2) {
          SquareContent()
        } else {
          MineContent({
            onOpenStats: (): void => {
              router.pushUrl({ url: 'pages/StatsPage' });
            }
          })
        }
      }
      .width('100%')
      .height('100%')
      .opacity(this.entered ? 1 : 0)
      .translate({ y: this.entered ? 0 : 8 })
      .animation({ duration: 300, curve: Curve.EaseOut })

      this.nav()

      if (this.sheet) {
        Column() {
          Column()
            .width('100%')
            .layoutWeight(1)
            .backgroundColor($r('app.color.ink'))
            .opacity(0.4)
            .onClick(() => {
              this.sheet = false;
            })
          Column() {
            Text($r('app.string.switch_school'))
              .fontSize($r('app.float.font_h2'))
              .fontColor($r('app.color.ink'))
              .width('100%')
            Row() {
              TextInput({ text: this.schoolKeyword, placeholder: $r('app.string.search_school') })
                .layoutWeight(1)
                .height(42)
                .backgroundColor($r('app.color.paper'))
                .onChange((value: string) => {
                  this.schoolKeyword = value;
                })
                .onSubmit(() => {
                  this.schoolQuery = this.schoolKeyword.trim();
                })
              Button($r('app.string.search_action'))
                .width(72)
                .height(42)
                .margin({ left: 8 })
                .fontSize($r('app.float.font_sub'))
                .fontColor($r('app.color.surface'))
                .backgroundColor($r('app.color.accent'))
                .onClick(() => {
                  this.schoolQuery = this.schoolKeyword.trim();
                })
            }
            .width('100%')
            .margin({ top: 12 })
            SchoolPicker({
              selectedId: $pickId,
              keyword: this.schoolQuery,
              schools: this.schools
            })
          }
          .width('100%')
          .padding(24)
          .backgroundColor($r('app.color.surface'))
          .borderRadius({ topLeft: 24, topRight: 24 })
        }
        .width('100%')
        .height('100%')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.paper'))
  }

  @Builder
  homeFeed() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text(this.greet())
              .fontSize($r('app.float.font_sub'))
              .fontColor($r('app.color.ink_3'))
              .width('100%')
            Text(this.nickname)
              .fontSize($r('app.float.font_h1'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.ink'))
              .width('100%')
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          WeatherChip()
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        Text(this.campusName.length > 0 ? this.campusName : this.schoolName)
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink'))
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .margin({ top: 12 })
          .backgroundColor($r('app.color.surface'))
          .borderRadius($r('app.float.pill_radius'))
          .border({ width: 1, color: $r('app.color.line') })
          .onClick(() => {
            this.sheet = true;
          })
        if (this.store.loaded) {
          this.nextCard()
        }
        SectionTitle({
          title: $r('app.string.section_ongoing'),
          more: $r('app.string.view_all'),
          onMore: (): void => {
            this.homeTab = 1;
          }
        })
          .margin({ top: 24 })
        if (!this.store.loaded || this.dataVersion < 0) {
          SkeletonList()
        } else if (this.campusCount() === 0) {
          EmptyView()
        } else {
          ForEach(this.preview(), (item: Pact, index: number) => {
            PactCard({
              pact: item,
              index: index,
              onTap: (): void => {
                router.pushUrl({ url: 'pages/DetailPage', params: { pactId: item.id } });
              }
            })
              .margin({ top: 12 })
          }, (item: Pact) => `${item.id}#${item.memberCount}`)
        }
      }
      .padding({ left: 20, right: 20, top: 16, bottom: 140 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  nextCard() {
    Column() {
      Row() {
        Text($r('app.string.next_kicker'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.accent'))
        Text($r('app.string.next_note'))
          .fontSize($r('app.float.font_cap'))
          .fontColor($r('app.color.ink_3'))
          .margin({ left: 8 })
      }
      .width('100%')
      if (this.upcoming().found) {
        Text(this.upcoming().pact.title)
          .fontSize($r('app.float.font_h2'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ink'))
          .width('100%')
          .maxLines(2)
          .margin({ top: 8 })
        Text(NextUp.leftText(this.upcoming().leftMinutes))
          .fontSize($r('app.float.font_body'))
          .fontColor($r('app.color.accent'))
          .width('100%')
          .margin({ top: 4 })
        Text(this.upcoming().pact.checkinDeadline)
          .fontSize($r('app.float.font_cap'))
          .fontColor($r('app.color.ink_3'))
          .width('100%')
          .margin({ top: 2 })
      } else if (this.upcoming().passedAll) {
        Text($r('app.string.next_passed'))
          .fontSize($r('app.float.font_body'))
          .fontColor($r('app.color.ink'))
          .width('100%')
          .margin({ top: 8 })
        Row() {
          Text($r('app.string.next_earliest'))
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.ink_3'))
          Text(this.upcoming().earliest)
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.ink'))
            .margin({ left: 6 })
        }
        .width('100%')
        .margin({ top: 4 })
      } else {
        Text($r('app.string.next_empty'))
          .fontSize($r('app.float.font_body'))
          .fontColor($r('app.color.ink_3'))
          .width('100%')
          .margin({ top: 8 })
      }
    }
    .width('100%')
    .margin({ top: 12 })
    .padding(16)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.surface'))
    .borderRadius($r('app.float.card_radius'))
    .border({ width: 1, color: $r('app.color.line') })
    .onClick(() => {
      const card = this.upcoming();
      if (!card.found || card.pact.id.length === 0) {
        return;
      }
      router.pushUrl({ url: 'pages/DetailPage', params: { pactId: card.pact.id } });
    })
  }

  @Builder
  nav() {
    Row() {
      this.tab(0, $r('app.string.tab_home'))
      this.tab(1, $r('app.string.tab_hall'))
      Stack({ alignContent: Alignment.Center }) {
        Row()
          .width(16)
          .height(2)
          .borderRadius(1)
          .backgroundColor($r('app.color.surface'))
        Column()
          .width(2)
          .height(16)
          .borderRadius(1)
          .backgroundColor($r('app.color.surface'))
      }
      .width(40)
      .height(40)
      .borderRadius(20)
      .backgroundColor($r('app.color.accent'))
      .scale({ x: this.plusDown ? 0.9 : 1, y: this.plusDown ? 0.9 : 1 })
      .rotate({ angle: this.plusDown ? -8 : 0 })
      .animation({ duration: 160, curve: Curve.EaseOut })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.plusDown = true;
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.plusDown = false;
        }
      })
      .onClick(() => router.pushUrl({ url: 'pages/PublishPage' }))
      this.tab(2, $r('app.string.tab_square'))
      this.tab(3, $r('app.string.tab_mine'))
    }
    .width('100%')
    .height(64)
    .padding({ left: 8, right: 8 })
    .justifyContent(FlexAlign.SpaceEvenly)
    .backgroundColor($r('app.color.surface'))
    .border({ width: { top: 1 }, color: $r('app.color.line') })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  tab(index: number, label: Resource) {
    Text(label)
      .fontSize($r('app.float.font_nav'))
      .fontColor(this.homeTab === index ? $r('app.color.accent') : $r('app.color.ink_3'))
      .fontWeight(this.homeTab === index ? FontWeight.Medium : FontWeight.Normal)
      .textAlign(TextAlign.Center)
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .borderRadius(14)
      .backgroundColor(this.homeTab === index ? $r('app.color.accent_soft') : $r('app.color.surface'))
      .onClick(() => {
        this.homeTab = index;
      })
  }

  private greet(): Resource {
    const hour = new Date().getHours();
    if (hour < 11) {
      return $r('app.string.greet_morning');
    }
    if (hour < 18) {
      return $r('app.string.greet_afternoon');
    }
    return $r('app.string.greet_evening');
  }

  private preview(): Pact[] {
    const all = this.store.filteredPacts(this.schoolId, 'all', '');
    if (all.length <= 2) {
      return all;
    }
    return all.slice(0, 2);
  }

  private onPick(): void {
    for (let i = 0; i < this.schools.length; i++) {
      if (this.schools[i].id === this.pickId) {
        AppStorage.setOrCreate('schoolId', this.schools[i].id);
        AppStorage.setOrCreate('schoolName', this.schools[i].name);
        AppStorage.setOrCreate('schoolCity', this.schools[i].city);
        this.campusName = this.schools[i].name;
        this.sheet = false;
      }
    }
  }

  private campusCount(): number {
    return Campus.countPacts(this.store.items, this.schoolId);
  }

  private upcoming(): NextUp {
    return NextUp.pick(this.store.items, this.schoolId, Date.now());
  }

  private stampPosts(fresh: Post[]): void {
    for (let i = 0; i < this.store.posts.length; i++) {
      for (let j = 0; j < fresh.length; j++) {
        if (this.store.posts[i].id === fresh[j].id && fresh[j].pactId.length > 0) {
          this.store.posts[i].pactId = fresh[j].pactId;
        }
      }
    }
  }

  private syncCity(): void {
    for (let i = 0; i < this.schools.length; i++) {
      if (this.schools[i].id === this.schoolId) {
        AppStorage.setOrCreate('schoolCity', this.schools[i].city);
      }
    }
  }

  private load(): void {
    Api.loadBundle().then((bundle: Bundle) => {
      if (!bundle.offline) {
        this.store.items = bundle.pacts;
        this.store.posts = bundle.posts;
        this.store.dirty = false;
      } else if (!this.store.dirty) {
        this.store.items = bundle.pacts;
        this.store.posts = bundle.posts;
      } else {
        this.stampPosts(bundle.posts);
      }
      this.store.offline = bundle.offline;
      this.store.loaded = true;
      const version = AppStorage.get<number>('dataVersion');
      AppStorage.set('dataVersion', (version === undefined ? 0 : version) + 1);
      if (bundle.offline) {
        showToast($r('app.string.offline_toast'));
      }
    }).catch(() => {
      this.store.items = MockData.pacts();
      this.store.posts = MockData.posts();
      this.store.offline = true;
      this.store.loaded = true;
      showToast($r('app.string.offline_toast'));
    });
  }
}
