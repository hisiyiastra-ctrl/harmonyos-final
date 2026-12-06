@Component
export struct CheckinCalendar {
  // @Prop：已经写入本机的打卡天数
  @Prop done: number = 0;
  // @Prop：今天是第几天
  @Prop today: number = 1;

  build() {
    Row() {
      ForEach(this.days(), (day: number) => {
        this.cell(day)
      }, (day: number) => `${day}`)
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
  }

  private days(): number[] {
    return [1, 2, 3, 4, 5, 6, 7];
  }

  @Builder
  cell(day: number) {
    if (day <= this.done) {
      Text('✓')
        .width(28)
        .height(28)
        .textAlign(TextAlign.Center)
        .fontSize(14)
        .fontColor($r('app.color.surface'))
        .backgroundColor($r('app.color.success'))
        .borderRadius(14)
    } else if (day === this.today) {
      Text(`${day}`)
        .width(28)
        .height(28)
        .textAlign(TextAlign.Center)
        .fontSize(12)
        .fontColor($r('app.color.accent'))
        .borderRadius(14)
        .border({ width: 2, color: $r('app.color.accent') })
    } else {
      Text(`${day}`)
        .width(28)
        .height(28)
        .textAlign(TextAlign.Center)
        .fontSize(12)
        .fontColor($r('app.color.ink_3'))
        .borderRadius(14)
        .border({ width: 1, color: $r('app.color.line') })
    }
  }
}
