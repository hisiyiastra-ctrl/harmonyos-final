@Component
export struct Bounce {
  @State down: boolean = false;
  @BuilderParam child: () => void = this.blank;

  @Builder
  blank() {
  }

  build() {
    Column() {
      this.child()
    }
    .scale({ x: this.down ? 0.94 : 1, y: this.down ? 0.94 : 1 })
    .rotate({ angle: this.down ? -6 : 0 })
    .animation({ duration: 160, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.down = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.down = false;
      }
    })
  }
}
