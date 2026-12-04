@Component
export struct PrimaryButton {
  @Prop label: ResourceStr = '';
  @Prop disabled: boolean = false;
  onTap: () => void = () => {};
  // @State：按下时缩放到 0.98，松手恢复
  @State down: boolean = false;

  build() {
    Button(this.label, { type: ButtonType.Normal })
      .width('100%')
      .height($r('app.float.btn_height'))
      .fontSize($r('app.float.font_title'))
      .fontWeight(FontWeight.Medium)
      .fontColor(this.disabled ? $r('app.color.ink_3') : $r('app.color.surface'))
      .backgroundColor(this.disabled ? $r('app.color.paper_deep') : (this.down ? $r('app.color.accent_press') : $r('app.color.accent')))
      .borderRadius($r('app.float.btn_radius'))
      .scale({ x: this.down && !this.disabled ? 0.98 : 1, y: this.down && !this.disabled ? 0.98 : 1 })
      .animation({ duration: 100, curve: Curve.EaseOut })
      .enabled(!this.disabled)
      .onTouch((e: TouchEvent) => {
        if (e.type === TouchType.Down) {
          this.down = true;
        } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
          this.down = false;
        }
      })
      .onClick(() => {
        if (!this.disabled) {
          this.onTap();
        }
      })
  }
}
