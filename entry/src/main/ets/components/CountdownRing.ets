import { DateUtil } from '../utils/DateUtil';

@Component
export struct CountdownRing {
  // @Prop：剩余秒数由打卡页单向传入
  @Prop @Watch('onTick') remain: number = 0;
  // @Prop：进入页面时的总秒数，圆环按这个比例减少
  @Prop total: number = 1;
  // @State：最后 10 秒数字脉冲
  @State pulse: number = 1;

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Progress({
        value: this.remain,
        total: this.total > 0 ? this.total : 1,
        type: ProgressType.Ring
      })
        .width($r('app.float.ring_size'))
        .height($r('app.float.ring_size'))
        .color(this.danger() ? $r('app.color.danger') : $r('app.color.accent'))
        .style({ strokeWidth: 8, enableSmoothEffect: true })
      Column() {
        Text(DateUtil.clock(this.remain))
          .fontSize($r('app.float.font_num_xl'))
          .fontWeight(FontWeight.Bold)
          .fontColor(this.danger() ? $r('app.color.danger') : $r('app.color.ink'))
          .scale({ x: this.pulse, y: this.pulse })
          .animation({ duration: 300, curve: Curve.EaseOut })
        Text($r('app.string.until_deadline'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_2'))
          .margin({ top: 4 })
      }
    }
    .width($r('app.float.ring_size'))
    .height($r('app.float.ring_size'))
  }

  private danger(): boolean {
    return this.remain > 0 && this.remain <= 10;
  }

  private onTick(): void {
    if (!this.danger()) {
      this.pulse = 1;
      return;
    }
    this.pulse = 1.04;
    setTimeout(() => {
      this.pulse = 1;
    }, 300);
  }
}
