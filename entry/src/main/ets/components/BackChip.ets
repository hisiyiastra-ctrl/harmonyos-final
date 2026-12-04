import { router } from '@kit.ArkUI';

@Component
export struct BackChip {
  @State down: boolean = false;

  build() {
    Row() {
      Stack({ alignContent: Alignment.Center }) {
        Row()
          .width(9)
          .height(2)
          .borderRadius(1)
          .backgroundColor($r('app.color.surface'))
          .rotate({ angle: -40 })
          .translate({ y: -3 })
        Row()
          .width(9)
          .height(2)
          .borderRadius(1)
          .backgroundColor($r('app.color.surface'))
          .rotate({ angle: 40 })
          .translate({ y: 3 })
      }
      .width(26)
      .height(26)
      .borderRadius(13)
      .backgroundColor($r('app.color.accent'))
      Text($r('app.string.back'))
        .fontSize($r('app.float.font_sub'))
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.accent'))
        .margin({ left: 8 })
    }
    .padding({ left: 6, right: 14, top: 4, bottom: 4 })
    .backgroundColor($r('app.color.sun_soft'))
    .borderRadius($r('app.float.pill_radius'))
    .border({ width: 1, color: $r('app.color.accent') })
    .rotate({ angle: this.down ? 0 : -8 })
    .scale({ x: this.down ? 0.94 : 1, y: this.down ? 0.94 : 1 })
    .animation({ duration: 160, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.down = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.down = false;
      }
    })
    .onClick(() => router.back())
  }
}
