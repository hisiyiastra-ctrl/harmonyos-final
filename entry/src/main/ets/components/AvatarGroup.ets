import { User } from '../model/User';

@Component
export struct AvatarGroup {
  @Prop users: User[] = [];

  build() {
    Row() {
      ForEach(this.shown(), (user: User, index: number) => {
        Text(this.initial(user.nickname))
          .width(24)
          .height(24)
          .fontSize(10)
          .fontColor($r('app.color.ink_2'))
          .textAlign(TextAlign.Center)
          .borderRadius(12)
          .backgroundColor($r('app.color.paper_deep'))
          .border({ width: 1, color: $r('app.color.surface') })
          .margin({ left: index === 0 ? 0 : -8 })
      }, (user: User) => user.id)
      if (this.extra() > 0) {
        Text(`+${this.extra()}`)
          .width(24)
          .height(24)
          .fontSize(10)
          .fontColor($r('app.color.ink_2'))
          .textAlign(TextAlign.Center)
          .borderRadius(12)
          .backgroundColor($r('app.color.paper_deep'))
          .margin({ left: -8 })
      }
    }
  }

  private shown(): User[] {
    if (this.users.length <= 4) {
      return this.users;
    }
    return this.users.slice(0, 4);
  }

  private extra(): number {
    if (this.users.length <= 4) {
      return 0;
    }
    return this.users.length - 4;
  }

  private initial(name: string): string {
    if (name.length === 0) {
      return '';
    }
    return name.substring(0, 1);
  }
}
