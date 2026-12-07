import { picker } from '@kit.CoreFileKit';
import { Cycle } from '../service/Cycle';
import { showToast } from '../utils/Toast';

@Component
export struct BodyProfile {
  @StorageLink('gender') gender: string = '';
  @StorageLink('periodStart') periodStart: number = 0;
  @StorageLink('periodEnd') periodEnd: number = 0;
  @StorageLink('blockSport') blockSport: boolean = true;
  @StorageLink('stayActive') stayActive: boolean = false;
  @StorageLink('proofUri') proofUri: string = '';
  @State days: string[] = [];
  @State startDraft: string = '';
  @State endDraft: string = '';

  aboutToAppear(): void {
    const list: string[] = [];
    for (let i = 1; i <= 31; i++) {
      list.push(`${i}`);
    }
    this.days = list;
    this.startDraft = this.periodStart > 0 ? `${this.periodStart}` : '';
    this.endDraft = this.periodEnd > 0 ? `${this.periodEnd}` : '';
  }

  build() {
    Column() {
      Text($r('app.string.gender_label'))
        .width('100%')
        .fontSize($r('app.float.font_cap'))
        .fontColor($r('app.color.ink_3'))
        .margin({ top: 16 })
      Row({ space: 8 }) {
        this.genderChip('male', $r('app.string.gender_male'))
        this.genderChip('female', $r('app.string.gender_female'))
        this.genderChip('', $r('app.string.gender_skip'))
      }
      .width('100%')
      .margin({ top: 8 })
      if (this.gender === 'female') {
        this.periodBox()
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  genderChip(value: string, label: Resource) {
    Text(label)
      .fontSize($r('app.float.font_sub'))
      .fontColor(this.gender === value ? $r('app.color.accent') : $r('app.color.ink_2'))
      .textAlign(TextAlign.Center)
      .layoutWeight(1)
      .height(36)
      .borderRadius($r('app.float.pill_radius'))
      .backgroundColor(this.gender === value ? $r('app.color.accent_soft') : $r('app.color.paper'))
      .border({ width: 1, color: this.gender === value ? $r('app.color.accent') : $r('app.color.line') })
      .onClick(() => {
        this.gender = value;
      })
  }

  @Builder
  periodBox() {
    Column() {
      Text($r('app.string.period_title'))
        .width('100%')
        .fontSize($r('app.float.font_body'))
        .fontColor($r('app.color.ink'))
        .margin({ top: 4 })
      Row() {
        Text($r('app.string.period_from'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_2'))
        TextPicker({ range: this.days, selected: this.wheel(this.periodStart) })
          .layoutWeight(1)
          .height(108)
          .canLoop(false)
          .onChange((_value: string | string[], index: number | number[]) => {
            const at = this.oneIndex(index);
            this.periodStart = at + 1;
            this.startDraft = `${at + 1}`;
          })
        Text($r('app.string.period_to'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_2'))
        TextPicker({ range: this.days, selected: this.wheel(this.periodEnd) })
          .layoutWeight(1)
          .height(108)
          .canLoop(false)
          .onChange((_value: string | string[], index: number | number[]) => {
            const at = this.oneIndex(index);
            this.periodEnd = at + 1;
            this.endDraft = `${at + 1}`;
          })
        Text($r('app.string.period_end'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_2'))
      }
      .width('100%')
      .margin({ top: 8 })
      .alignItems(VerticalAlign.Center)
      Text($r('app.string.period_type'))
        .fontSize($r('app.float.font_cap'))
        .fontColor($r('app.color.ink_3'))
        .margin({ top: 4 })
      Row() {
        TextInput({ text: this.startDraft, placeholder: '几号' })
          .layoutWeight(1)
          .height(36)
          .type(InputType.Number)
          .backgroundColor($r('app.color.surface'))
          .borderRadius($r('app.float.tag_radius'))
          .onChange((value: string) => {
            this.startDraft = value;
            const day = this.parseDay(value);
            if (day > 0) {
              this.periodStart = day;
            }
          })
        Text($r('app.string.period_to'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.ink_2'))
          .margin({ left: 8, right: 8 })
        TextInput({ text: this.endDraft, placeholder: '几号' })
          .layoutWeight(1)
          .height(36)
          .type(InputType.Number)
          .backgroundColor($r('app.color.surface'))
          .borderRadius($r('app.float.tag_radius'))
          .onChange((value: string) => {
            this.endDraft = value;
            const day = this.parseDay(value);
            if (day > 0) {
              this.periodEnd = day;
            }
          })
      }
      .width('100%')
      .margin({ top: 6 })
      this.switchRow($r('app.string.sport_limit'), this.blockSport, (): void => {
        this.blockSport = !this.blockSport;
      })
      this.switchRow($r('app.string.stay_active'), this.stayActive, (): void => {
        this.stayActive = !this.stayActive;
      })
      Text(this.status())
        .width('100%')
        .fontSize($r('app.float.font_cap'))
        .fontColor($r('app.color.ink_3'))
        .margin({ top: 8 })
      Text(this.proofUri.length > 0 ? $r('app.string.proof_done') : $r('app.string.proof_btn'))
        .fontSize($r('app.float.font_sub'))
        .fontColor($r('app.color.accent'))
        .margin({ top: 10 })
        .onClick(() => this.pickProof())
    }
    .width('100%')
    .margin({ top: 12 })
    .padding(12)
    .borderRadius($r('app.float.card_radius'))
    .backgroundColor($r('app.color.paper'))
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  switchRow(label: Resource, on: boolean, flip: () => void) {
    Row() {
      Text(label)
        .fontSize($r('app.float.font_sub'))
        .fontColor($r('app.color.ink'))
        .layoutWeight(1)
      Text(on ? $r('app.string.switch_on') : $r('app.string.switch_off'))
        .fontSize($r('app.float.font_cap'))
        .fontColor(on ? $r('app.color.accent') : $r('app.color.ink_3'))
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .borderRadius($r('app.float.pill_radius'))
        .backgroundColor(on ? $r('app.color.accent_soft') : $r('app.color.surface'))
        .border({ width: 1, color: on ? $r('app.color.accent') : $r('app.color.line') })
    }
    .width('100%')
    .margin({ top: 10 })
    .onClick(() => flip())
  }

  private wheel(day: number): number {
    if (day < 1) {
      return 0;
    }
    if (day > 31) {
      return 30;
    }
    return day - 1;
  }

  private oneIndex(index: number | number[]): number {
    if (typeof index === 'number') {
      return index;
    }
    if (index.length > 0) {
      return index[0];
    }
    return 0;
  }

  private parseDay(raw: string): number {
    const text = raw.trim();
    if (text.length === 0) {
      return 0;
    }
    const day = Number.parseInt(text, 10);
    if (Number.isNaN(day) || day < 1 || day > 31) {
      return 0;
    }
    return day;
  }

  private status(): string {
    if (this.periodStart < 1 || this.periodEnd < 1) {
      return '先选每月大概从几号到几号';
    }
    if (this.proofUri.length === 0) {
      return '上传证据后，豁免和剧烈运动限制才会生效';
    }
    if (Cycle.inWindow() && !this.stayActive) {
      return '今天在这个范围内，打卡按豁免记';
    }
    if (this.stayActive && this.blockSport) {
      return '这几天照常活动，但不参加剧烈运动';
    }
    if (this.stayActive) {
      return '这几天照常活动，不使用豁免';
    }
    return '到了这几天不用打卡，不算缺席';
  }

  private pickProof(): void {
    const option = new picker.PhotoSelectOptions();
    option.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
    option.maxSelectNumber = 1;
    const view = new picker.PhotoViewPicker();
    view.select(option).then((result: picker.PhotoSelectResult) => {
      if (result.photoUris.length > 0) {
        this.proofUri = result.photoUris[0];
        showToast($r('app.string.proof_done'));
      }
    }).catch(() => {
      showToast($r('app.string.proof_fail'));
    });
  }
}
