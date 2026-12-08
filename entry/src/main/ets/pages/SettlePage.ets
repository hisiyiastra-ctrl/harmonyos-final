import { router } from '@kit.ArkUI';
import { BackChip } from '../components/BackChip';
import { WeatherChip } from '../components/WeatherChip';
import { GhostButton } from '../components/GhostButton';
import { PrimaryButton } from '../components/PrimaryButton';

interface SettleParams {
  mode: string;
  pactId: string;
}

@Entry
@Component
struct SettlePage {
  // @State：三态切换，all_pass / partial_fail / revived
  @State mode: string = 'partial_fail';
  // @State：印章落下
  @State dropped: boolean = false;

  aboutToAppear(): void {
    const raw = router.getParams();
    if (raw !== undefined) {
      const params = raw as SettleParams;
      if (params.mode !== undefined && params.mode.length > 0) {
        this.mode = params.mode;
      }
    }
    setTimeout(() => {
      this.dropped = true;
    }, 40);
  }

  build() {
    Column() {
      Row() {
        BackChip()
        Blank()
        WeatherChip()
      }
      .width('100%')
      .height(84)
      .padding({ left: 16, right: 12 })
      .alignItems(VerticalAlign.Center)
      .zIndex(2)
      Column() {
        Text(this.stamp())
          .width(132)
          .height(132)
          .textAlign(TextAlign.Center)
          .fontSize(23)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.tone())
          .border({ width: 3, color: this.tone() })
          .borderRadius($r('app.float.tag_radius'))
          .rotate({ angle: -12 })
          .scale(this.dropped ? { x: 1, y: 1 } : { x: 1.3, y: 1.3 })
          .opacity(this.dropped ? 1 : 0)
          .animation({ duration: 450, curve: Curve.EaseOut })
        Text(this.title())
          .fontSize($r('app.float.font_display'))
          .fontWeight(FontWeight.Bold)
          .fontColor(this.tone())
          .margin({ top: 24 })
        Text(this.sub())
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_2'))
          .margin({ top: 8 })
          .textAlign(TextAlign.Center)
      }
      .margin({ top: 32 })
      .alignItems(HorizontalAlign.Center)
      Column() {
        Text($r('app.string.fee_title'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_2'))
          .width('100%')
        Text(this.fee())
          .fontSize($r('app.float.font_title'))
          .fontColor(this.tone())
          .margin({ top: 8 })
          .width('100%')
        if (this.mode === 'partial_fail') {
          Text($r('app.string.treat_line'))
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.ink'))
            .margin({ top: 12 })
            .width('100%')
          Text($r('app.string.treat_code'))
            .fontSize($r('app.float.font_cap'))
            .fontColor($r('app.color.gold'))
            .margin({ top: 4 })
            .width('100%')
        }
      }
      .width('100%')
      .padding(16)
      .margin({ left: 20, right: 20, top: 24 })
      .backgroundColor($r('app.color.surface'))
      .borderRadius($r('app.float.card_radius'))
      .border({ width: 1, color: $r('app.color.line') })
      if (this.mode === 'partial_fail') {
        Column() {
          Text($r('app.string.broadcast_title'))
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.ink_2'))
            .width('100%')
          Text($r('app.string.broadcast_body'))
            .fontSize($r('app.float.font_body'))
            .fontColor($r('app.color.ink'))
            .margin({ top: 8 })
            .width('100%')
        }
        .width('100%')
        .padding(16)
        .margin({ left: 20, right: 20, top: 12 })
        .backgroundColor($r('app.color.surface'))
        .borderRadius($r('app.float.card_radius'))
        .border({ width: 1, color: $r('app.color.line') })
      }
      Blank()
      Text($r('app.string.demo_switch'))
        .fontSize($r('app.float.font_cap'))
        .fontColor($r('app.color.ink_3'))
      Row({ space: 8 }) {
        this.switchChip('all_pass', $r('app.string.demo_pass'))
        this.switchChip('partial_fail', $r('app.string.demo_fail'))
        this.switchChip('revived', $r('app.string.demo_revive'))
      }
      .margin({ top: 8 })
      GhostButton({ label: $r('app.string.view_square'), onTap: (): void => this.toSquare() })
        .margin({ left: 20, right: 20, top: 12 })
      PrimaryButton({ label: $r('app.string.again'), onTap: (): void => {
        router.pushUrl({ url: 'pages/PublishPage' });
      } })
        .margin({ left: 20, right: 20, top: 8, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.paper'))
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  switchChip(mode: string, label: Resource) {
    Text(label)
      .fontSize($r('app.float.font_cap'))
      .fontColor(this.mode === mode ? $r('app.color.surface') : $r('app.color.ink_2'))
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .borderRadius($r('app.float.pill_radius'))
      .backgroundColor(this.mode === mode ? $r('app.color.ink') : $r('app.color.surface'))
      .onClick(() => {
        this.mode = mode;
        this.dropped = false;
        setTimeout(() => {
          this.dropped = true;
        }, 40);
      })
  }

  private stamp(): Resource {
    if (this.mode === 'all_pass') return $r('app.string.settle_pass_stamp');
    if (this.mode === 'revived') return $r('app.string.settle_revive_stamp');
    return $r('app.string.settle_fail_stamp');
  }

  private title(): Resource {
    if (this.mode === 'all_pass') return $r('app.string.settle_pass_title');
    if (this.mode === 'revived') return $r('app.string.settle_revive_title');
    return $r('app.string.settle_fail_title');
  }

  private sub(): Resource {
    if (this.mode === 'all_pass') return $r('app.string.settle_pass_sub');
    if (this.mode === 'revived') return $r('app.string.settle_revive_sub');
    return $r('app.string.settle_fail_sub');
  }

  private fee(): Resource {
    if (this.mode === 'all_pass') return $r('app.string.fee_refund');
    if (this.mode === 'revived') return $r('app.string.fee_revive');
    return $r('app.string.fee_service');
  }

  private tone(): ResourceColor {
    if (this.mode === 'all_pass') return $r('app.color.success');
    if (this.mode === 'revived') return $r('app.color.accent');
    return $r('app.color.danger');
  }

  private toSquare(): void {
    AppStorage.setOrCreate('homeTab', 2);
    router.back();
  }
}
