import { Pact } from '../model/Pact';
import { DateUtil } from '../utils/DateUtil';
import { AvatarGroup } from './AvatarGroup';
import { StatusTag } from './StatusTag';

@Component
export struct PactCard {
  // @ObjectLink：人数或状态变化时只刷新这一张卡片
  @ObjectLink pact: Pact;
  // @Prop：列表错峰出现的序号
  @Prop index: number = 0;
  onTap: () => void = () => {};
  // @State：卡片淡入上移
  @State shown: boolean = false;
  @State down: boolean = false;

  aboutToAppear(): void {
    setTimeout(() => {
      this.shown = true;
    }, this.index * 40);
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column() {
        Row() {
          this.typeChip()
          Blank()
          StatusTag({ status: this.pact.status, result: this.pact.result, stamp: true })
        }
        .width('100%')
        Text(this.pact.title)
          .fontSize($r('app.float.font_title'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ink'))
          .maxLines(2)
          .margin({ top: 8 })
        Row() {
          Text(`${this.pact.memberCount}/${this.pact.maxMembers}`)
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.ink'))
          Text($r('app.string.people_word'))
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.ink_2'))
            .margin({ left: 4 })
          Text('·')
            .fontColor($r('app.color.ink_3'))
            .margin({ left: 8, right: 8 })
          Text($r('app.string.deposit_word'))
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.ink_2'))
          Text(` ¥${this.pact.deposit}`)
            .fontSize($r('app.float.font_sub'))
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.ink'))
        }
        .margin({ top: 8 })
        Row() {
          AvatarGroup({ users: this.pact.members })
          if (this.gap() > 0) {
            Text($r('app.string.remain_prefix'))
              .fontSize($r('app.float.font_cap'))
              .fontColor($r('app.color.ink_3'))
              .margin({ left: 8 })
            Text(` ${this.gap()} `)
              .fontSize($r('app.float.font_cap'))
              .fontColor($r('app.color.ink_3'))
            Text($r('app.string.people_word'))
              .fontSize($r('app.float.font_cap'))
              .fontColor($r('app.color.ink_3'))
          } else {
            Text($r('app.string.full_people'))
              .fontSize($r('app.float.font_cap'))
              .fontColor($r('app.color.ink_3'))
              .margin({ left: 8 })
          }
        }
        .margin({ top: 8 })
        this.dashes()
        Row() {
          Text(this.pact.checkinDeadline)
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.ink_2'))
          Blank()
          Text(this.clockText())
            .fontSize($r('app.float.font_sub'))
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.accent'))
        }
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius($r('app.float.card_radius'))
      .border({ width: 1, color: $r('app.color.line') })
    }
    .width('100%')
    .opacity(this.shown ? 1 : 0)
    .translate({ y: this.shown ? 0 : 8 })
    .scale({ x: this.down ? 0.97 : 1, y: this.down ? 0.97 : 1 })
    .rotate({ angle: this.down ? -2 : 0 })
    .animation({ duration: 180, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.down = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.down = false;
      }
    })
    .onClick(() => this.onTap())
  }

  @Builder
  typeChip() {
    Text(this.typeLabel())
      .fontSize($r('app.float.font_cap'))
      .fontColor(this.typeColor())
      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
      .borderRadius($r('app.float.tag_radius'))
      .backgroundColor(this.typeSoft())
  }

  @Builder
  dashes() {
    Row() {
      ForEach(this.dashIndex(), (item: number) => {
        Column()
          .width(8)
          .height(1)
          .backgroundColor($r('app.color.line'))
          .margin({ right: 4 })
      }, (item: number) => `${item}`)
    }
    .width('100%')
    .margin({ top: 12, bottom: 12 })
  }

  private dashIndex(): number[] {
    return [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
  }

  private gap(): number {
    const left = this.pact.maxMembers - this.pact.memberCount;
    if (left < 0) {
      return 0;
    }
    return left;
  }

  private clockText(): string {
    const left = DateUtil.secondsUntil(this.pact.checkinDeadline);
    if (left <= 0) {
      return '00:00';
    }
    return DateUtil.clock(left);
  }

  private typeLabel(): Resource {
    if (this.pact.type === 'study') {
      return $r('app.string.type_study');
    }
    if (this.pact.type === 'run') {
      return $r('app.string.type_run');
    }
    if (this.pact.type === 'exam') {
      return $r('app.string.type_exam');
    }
    return $r('app.string.type_morning');
  }

  private typeColor(): ResourceColor {
    if (this.pact.type === 'study') {
      return $r('app.color.success');
    }
    if (this.pact.type === 'run') {
      return $r('app.color.accent');
    }
    if (this.pact.type === 'exam') {
      return $r('app.color.ink_2');
    }
    return $r('app.color.gold');
  }

  private typeSoft(): ResourceColor {
    if (this.pact.type === 'study') {
      return $r('app.color.success_soft');
    }
    if (this.pact.type === 'run') {
      return $r('app.color.accent_soft');
    }
    if (this.pact.type === 'exam') {
      return $r('app.color.paper_deep');
    }
    return $r('app.color.sun_soft');
  }
}
