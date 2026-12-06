@CustomDialog
export struct JoinPayDialog {
  controller: CustomDialogController;
  onConfirm: () => void = () => {};

  build() {
    Column({ space: 12 }) {
      Text($r('app.string.pay_title'))
        .fontSize($r('app.float.font_h2'))
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.ink'))
        .width('100%')
      Text($r('app.string.pay_body'))
        .fontSize($r('app.float.font_sub'))
        .fontColor($r('app.color.ink_2'))
        .width('100%')
      Button($r('app.string.cancel'), { type: ButtonType.Normal })
        .width('100%')
        .height(44)
        .fontColor($r('app.color.ink'))
        .backgroundColor($r('app.color.surface'))
        .border({ width: 1, color: $r('app.color.line') })
        .borderRadius($r('app.float.btn_radius'))
        .onClick(() => this.controller.close())
      Button($r('app.string.pay_confirm'), { type: ButtonType.Normal })
        .width('100%')
        .height($r('app.float.btn_height'))
        .fontColor($r('app.color.surface'))
        .backgroundColor($r('app.color.accent'))
        .borderRadius($r('app.float.btn_radius'))
        .onClick(() => {
          this.onConfirm();
          this.controller.close();
        })
    }
    .width(300)
    .padding(24)
    .backgroundColor($r('app.color.surface'))
    .borderRadius($r('app.float.card_radius'))
  }
}
