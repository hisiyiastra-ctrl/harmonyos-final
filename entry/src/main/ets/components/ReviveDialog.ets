@CustomDialog
export struct ReviveDialog {
  controller: CustomDialogController;
  onConfirm: () => void = () => {};
  // @StorageLink：打开弹窗前写入剩余时间
  @StorageLink('remainClock') remainClock: string = '';

  build() {
    Column({ space: 12 }) {
      Row() {
        Text($r('app.string.give_up_prefix'))
          .fontSize($r('app.float.font_h2'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ink'))
        Text(` ${this.remainClock} `)
          .fontSize($r('app.float.font_h2'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.accent'))
        Text($r('app.string.give_up_suffix'))
          .fontSize($r('app.float.font_h2'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ink'))
      }
      .width('100%')
      Text($r('app.string.revive_body'))
        .fontSize($r('app.float.font_sub'))
        .fontColor($r('app.color.ink_2'))
        .width('100%')
      Row() {
        Text($r('app.string.revive_card'))
          .fontSize($r('app.float.font_body'))
          .fontColor($r('app.color.ink'))
        Blank()
        Text($r('app.string.revive_price'))
          .fontSize($r('app.float.font_h2'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.accent'))
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.accent_soft'))
      .borderRadius($r('app.float.btn_radius'))
      Button($r('app.string.revive_now'), { type: ButtonType.Normal })
        .width('100%')
        .height($r('app.float.btn_height'))
        .fontSize($r('app.float.font_title'))
        .fontColor($r('app.color.surface'))
        .backgroundColor($r('app.color.accent'))
        .borderRadius($r('app.float.btn_radius'))
        .onClick(() => {
          this.onConfirm();
          this.controller.close();
        })
      Text($r('app.string.revive_limit'))
        .fontSize($r('app.float.font_cap'))
        .fontColor($r('app.color.ink_3'))
    }
    .width('100%')
    .padding(24)
    .backgroundColor($r('app.color.surface'))
    .borderRadius($r('app.float.card_radius'))
  }

}
