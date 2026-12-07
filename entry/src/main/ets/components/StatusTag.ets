@Component
export struct StatusTag {
  @Prop status: string = 'recruiting';
  @Prop result: string = '';
  @Prop stamp: boolean = false;

  build() {
    Text(this.label())
      .fontSize($r('app.float.font_cap'))
      .fontWeight(FontWeight.Medium)
      .fontColor(this.color())
      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
      .borderRadius($r('app.float.tag_radius'))
      .backgroundColor(this.stamp ? $r('app.color.surface') : this.soft())
      .border(this.stamp ? { width: 2, color: this.color() } : { width: 0, color: this.soft() })
      .rotate({ angle: this.stamp ? -8 : 0 })
  }

  private label(): Resource {
    if (this.status === 'running') {
      return $r('app.string.status_running');
    }
    if (this.status === 'settled' && this.result === 'partial_fail') {
      return $r('app.string.status_failed');
    }
    if (this.status === 'settled') {
      return $r('app.string.status_passed');
    }
    return $r('app.string.status_recruiting');
  }

  private color(): ResourceColor {
    if (this.status === 'running') {
      return $r('app.color.ink_2');
    }
    if (this.status === 'settled' && this.result === 'partial_fail') {
      return $r('app.color.danger');
    }
    if (this.status === 'settled') {
      return $r('app.color.success');
    }
    return $r('app.color.accent');
  }

  private soft(): ResourceColor {
    if (this.status === 'settled' && this.result === 'partial_fail') {
      return $r('app.color.danger_soft');
    }
    if (this.status === 'settled') {
      return $r('app.color.success_soft');
    }
    if (this.status === 'running') {
      return $r('app.color.paper_deep');
    }
    return $r('app.color.accent_soft');
  }
}
