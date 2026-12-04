@Component
export struct GhostButton {
  @Prop label: ResourceStr = '';
  onTap: () => void = () => {};

  build() {
    Button(this.label, { type: ButtonType.Normal })
      .width('100%')
      .height($r('app.float.btn_height'))
      .fontSize($r('app.float.font_title'))
      .fontWeight(FontWeight.Medium)
      .fontColor($r('app.color.ink'))
      .backgroundColor($r('app.color.surface'))
      .border({ width: 1, color: $r('app.color.line') })
      .borderRadius($r('app.float.btn_radius'))
      .onClick(() => this.onTap())
  }
}
