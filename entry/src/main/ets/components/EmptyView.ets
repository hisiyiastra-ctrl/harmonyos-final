@Component
export struct EmptyView {
  // @Prop：empty 空列表，error 可重试，search 搜索无结果
  @Prop mode: string = 'empty';
  onRetry: () => void = () => {};

  build() {
    Column({ space: 8 }) {
      Stack({ alignContent: Alignment.Center }) {
        Column()
          .width(96)
          .height(96)
          .borderRadius(48)
          .backgroundColor($r('app.color.paper_deep'))
        Column()
          .width(36)
          .height(36)
          .borderRadius(8)
          .border({ width: 2, color: $r('app.color.ink_3') })
        Column()
          .width(16)
          .height(4)
          .borderRadius(2)
          .backgroundColor($r('app.color.sun'))
          .margin({ top: 28 })
      }
      .width(96)
      .height(96)
      Text(this.title())
        .fontSize($r('app.float.font_body'))
        .fontColor($r('app.color.ink_2'))
      Text(this.sub())
        .fontSize($r('app.float.font_sub'))
        .fontColor($r('app.color.ink_3'))
      if (this.mode === 'error') {
        Text($r('app.string.retry'))
          .fontSize($r('app.float.font_body'))
          .fontColor($r('app.color.accent'))
          .margin({ top: 8 })
          .onClick(() => this.onRetry())
      }
    }
    .width('100%')
    .padding({ top: 48 })
    .alignItems(HorizontalAlign.Center)
  }

  private title(): Resource {
    if (this.mode === 'error') {
      return $r('app.string.error_title');
    }
    if (this.mode === 'search') {
      return $r('app.string.empty_search_title');
    }
    if (this.mode === 'post') {
      return $r('app.string.empty_post_title');
    }
    return $r('app.string.empty_pact_title');
  }

  private sub(): Resource {
    if (this.mode === 'error') {
      return $r('app.string.error_sub');
    }
    if (this.mode === 'search') {
      return $r('app.string.empty_search_sub');
    }
    if (this.mode === 'post') {
      return $r('app.string.empty_post_sub');
    }
    return $r('app.string.empty_pact_sub');
  }
}
