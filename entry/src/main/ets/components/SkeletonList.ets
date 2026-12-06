@Component
export struct SkeletonList {
  build() {
    Column({ space: 12 }) {
      this.block()
      this.block()
      this.block()
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 12 })
  }

  @Builder
  block() {
    Column()
      .width('100%')
      .height(120)
      .borderRadius($r('app.float.card_radius'))
      .backgroundColor($r('app.color.paper_deep'))
  }
}
