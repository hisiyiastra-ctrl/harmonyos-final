@Component
export struct SectionTitle {
  @Prop title: ResourceStr = '';
  @Prop more: ResourceStr = '';
  onMore: () => void = () => {};

  build() {
    Row() {
      Text(this.title)
        .fontSize($r('app.float.font_h2'))
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.ink'))
      Blank()
      Text(this.more)
        .fontSize($r('app.float.font_sub'))
        .fontColor($r('app.color.accent'))
        .onClick(() => this.onMore())
    }
    .width('100%')
  }
}
