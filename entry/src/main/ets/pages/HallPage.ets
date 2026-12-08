import { router } from '@kit.ArkUI';
import { Pact } from '../model/Pact';
import { PactStore } from '../viewmodel/PactStore';
import { PactCard } from '../components/PactCard';
import { EmptyView } from '../components/EmptyView';
import { SkeletonList } from '../components/SkeletonList';
import { showToast } from '../utils/Toast';
import { WeatherChip } from '../components/WeatherChip';

@Component
export struct HallContent {
  // @Link：大厅搜索关键字
  @Link keyword: string;
  // @StorageLink：分校隔离用的学校
  @StorageLink('schoolId') schoolId: string = '';
  // @StorageLink：契约数据
  @StorageLink('pactStore') store: PactStore = new PactStore();
  // @StorageLink：数据版本变化时重绘列表
  @StorageLink('dataVersion') dataVersion: number = 0;
  // @State：筛选胶囊
  @State filter: string = 'all';
  // @State：下拉刷新
  @State refreshing: boolean = false;
  // @State：请求三态
  @State phase: string = 'loading';
  @State chipDown: string = '';

  aboutToAppear(): void {
    this.syncPhase();
  }

  build() {
    Column() {
      Row() {
        Blank()
        WeatherChip()
      }
      .width('100%')
      .padding({ left: 20, right: 16, top: 8 })
      if (this.store.offline) {
        Text($r('app.string.offline_banner'))
          .fontSize($r('app.float.font_cap'))
          .fontColor($r('app.color.ink_2'))
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding(8)
          .backgroundColor($r('app.color.sun_soft'))
      }
      TextInput({ text: this.keyword, placeholder: $r('app.string.search_pact') })
        .height($r('app.float.input_height'))
        .placeholderColor($r('app.color.ink_3'))
        .fontColor($r('app.color.ink'))
        .backgroundColor($r('app.color.surface'))
        .borderRadius($r('app.float.btn_radius'))
        .border({ width: 1, color: $r('app.color.line') })
        .margin({ left: 20, right: 20, top: 8 })
        .onChange((value: string) => this.onKeyword(value))
      Scroll() {
        Row({ space: 8 }) {
          this.chip('all', $r('app.string.filter_all'))
          this.chip('morning', $r('app.string.filter_morning'))
          this.chip('study', $r('app.string.filter_study'))
          this.chip('run', $r('app.string.filter_run'))
          this.chip('exam', $r('app.string.filter_exam'))
        }
        .padding({ left: 20, right: 20 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .margin({ top: 12 })
      .height(40)
      if (this.phase === 'loading' || !this.store.loaded) {
        SkeletonList()
      } else if (this.phase === 'error') {
        EmptyView({ mode: 'error', onRetry: (): void => this.retry() })
      } else if (this.rows().length === 0) {
        EmptyView({ mode: this.keyword.trim().length > 0 ? 'search' : 'empty' })
      } else {
        Refresh({ refreshing: $$this.refreshing }) {
          List({ space: 12 }) {
            ForEach(this.rows(), (item: Pact, index: number) => {
              ListItem() {
                PactCard({
                  pact: item,
                  index: index,
                  onTap: (): void => this.open(item.id)
                })
              }
            }, (item: Pact) => `${item.id}#${item.memberCount}`)
          }
          .width('100%')
          .height('100%')
          .padding({ left: 20, right: 20, bottom: 120 })
        }
        .onRefreshing(() => this.retry())
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.paper'))
  }

  @Builder
  chip(type: string, label: Resource) {
    Text(label)
      .fontSize($r('app.float.font_sub'))
      .fontWeight(this.filter === type ? FontWeight.Medium : FontWeight.Normal)
      .fontColor(this.filter === type ? $r('app.color.surface') : $r('app.color.ink_2'))
      .height($r('app.float.chip_height'))
      .padding({ left: 16, right: 16 })
      .borderRadius($r('app.float.pill_radius'))
      .backgroundColor(this.filter === type ? $r('app.color.ink') : $r('app.color.surface'))
      .border({ width: 1, color: this.filter === type ? $r('app.color.ink') : $r('app.color.line') })
      .scale({ x: this.chipDown === type ? 0.94 : 1, y: this.chipDown === type ? 0.94 : 1 })
      .rotate({ angle: this.chipDown === type ? -6 : 0 })
      .animation({ duration: 160, curve: Curve.EaseOut })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.chipDown = type;
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.chipDown = '';
        }
      })
      .onClick(() => {
        this.filter = type;
      })
  }

  private rows(): Pact[] {
    if (this.dataVersion < 0) {
      return [];
    }
    return this.store.filteredPacts(this.schoolId, this.filter, this.keyword);
  }

  private onKeyword(value: string): void {
    this.keyword = value;
  }

  private syncPhase(): void {
    this.phase = this.store.loaded ? 'ready' : 'loading';
  }

  private retry(): void {
    this.phase = 'loading';
    this.refreshing = true;
    setTimeout(() => {
      this.phase = 'ready';
      this.refreshing = false;
      if (this.store.offline) {
        showToast($r('app.string.offline_toast'));
      }
    }, 400);
  }

  private open(id: string): void {
    router.pushUrl({ url: 'pages/DetailPage', params: { pactId: id } });
  }
}
