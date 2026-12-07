import { WeatherBook } from '../service/Weather';

@Component
export struct WeatherChip {
  @StorageLink('schoolCity') @Watch('onCity') city: string = '';
  @StorageLink('weatherCity') weatherCity: string = '';
  @StorageLink('weatherTemp') weatherTemp: number = -99;
  @StorageLink('weatherCode') weatherCode: number = -1;
  @StorageLink('weatherLabel') weatherLabel: string = '';
  @StorageLink('weatherTip') weatherTip: string = '';
  @State busy: boolean = false;

  aboutToAppear(): void {
    this.load();
  }

  onCity(): void {
    this.load();
  }

  build() {
    Column() {
      Row() {
        this.mark()
        Text(this.weatherTemp < -90 ? '--°' : `${this.weatherTemp}°`)
          .fontSize($r('app.float.font_sub'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ink'))
          .margin({ left: 6 })
        Text(this.weatherLabel.length > 0 ? this.weatherLabel : '天气')
          .fontSize($r('app.float.font_cap'))
          .fontColor($r('app.color.ink_2'))
          .margin({ left: 4 })
      }
      Text(this.line())
        .width(128)
        .maxLines(2)
        .fontSize($r('app.float.font_cap'))
        .fontColor($r('app.color.ink_3'))
        .margin({ top: 2 })
    }
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 8, right: 8, top: 6, bottom: 6 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .border({ width: 1, color: $r('app.color.line') })
  }

  @Builder
  mark() {
    if (WeatherBook.kind(this.weatherCode) === 'sun') {
      Column()
        .width(16)
        .height(16)
        .borderRadius(8)
        .backgroundColor($r('app.color.sun'))
    } else if (WeatherBook.kind(this.weatherCode) === 'storm') {
      Column() {
        Column()
          .width(16)
          .height(7)
          .borderRadius(4)
          .backgroundColor($r('app.color.ink_3'))
        Column()
          .width(3)
          .height(9)
          .borderRadius(1)
          .backgroundColor($r('app.color.accent'))
          .rotate({ angle: 18 })
          .margin({ top: 1 })
      }
    } else if (WeatherBook.kind(this.weatherCode) === 'rain') {
      Column() {
        Column()
          .width(16)
          .height(7)
          .borderRadius(4)
          .backgroundColor($r('app.color.ink_3'))
        Row({ space: 2 }) {
          Column().width(2).height(6).backgroundColor($r('app.color.ink_2'))
          Column().width(2).height(6).backgroundColor($r('app.color.ink_2'))
          Column().width(2).height(6).backgroundColor($r('app.color.ink_2'))
        }
        .margin({ top: 2 })
      }
    } else if (WeatherBook.kind(this.weatherCode) === 'snow') {
      Column() {
        Column()
          .width(16)
          .height(7)
          .borderRadius(4)
          .backgroundColor($r('app.color.ink_3'))
        Row({ space: 3 }) {
          Column().width(3).height(3).borderRadius(2).backgroundColor($r('app.color.ink_2'))
          Column().width(3).height(3).borderRadius(2).backgroundColor($r('app.color.ink_2'))
        }
        .margin({ top: 2 })
      }
    } else if (WeatherBook.kind(this.weatherCode) === 'fog') {
      Column({ space: 2 }) {
        Column().width(16).height(2).borderRadius(1).backgroundColor($r('app.color.ink_3'))
        Column().width(12).height(2).borderRadius(1).backgroundColor($r('app.color.ink_3'))
        Column().width(14).height(2).borderRadius(1).backgroundColor($r('app.color.ink_3'))
      }
    } else {
      Row() {
        Column()
          .width(10)
          .height(10)
          .borderRadius(5)
          .backgroundColor($r('app.color.ink_3'))
        Column()
          .width(12)
          .height(8)
          .borderRadius(4)
          .backgroundColor($r('app.color.line'))
          .margin({ left: -4, top: 3 })
      }
    }
  }

  private line(): string {
    if (this.city.length === 0) {
      return '选好学校就能看天气';
    }
    if (this.weatherTip.length > 0) {
      return this.weatherTip;
    }
    return '正在看本校的天';
  }

  private load(): void {
    if (this.city.length === 0 || this.busy) {
      return;
    }
    if (this.weatherCity === this.city && this.weatherCode >= 0) {
      return;
    }
    const city = this.city;
    this.busy = true;
    this.weatherTip = '正在看本校的天';
    WeatherBook.load(city).then((now) => {
      if (now.ok) {
        this.weatherCity = city;
        this.weatherTemp = now.temp;
        this.weatherCode = now.code;
        this.weatherLabel = now.label;
      } else {
        this.weatherLabel = '';
        this.weatherCode = -1;
        this.weatherTemp = -99;
      }
      this.weatherTip = now.tip;
      this.busy = false;
    });
  }
}
