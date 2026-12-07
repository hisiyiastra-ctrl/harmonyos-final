import { School } from '../model/School';

@Component
export struct SchoolPicker {
  // @Link：选中学校和登录页、切换弹层双向同步
  @Link selectedId: string;
  @Prop keyword: string = '';
  @Prop schools: School[] = [];

  build() {
    Column() {
      Text(this.hint())
        .width('100%')
        .fontSize($r('app.float.font_cap'))
        .fontColor($r('app.color.ink_3'))
        .margin({ top: 8, bottom: 4 })
      Scroll() {
        Column() {
          ForEach(this.shown(), (school: School) => {
            Row() {
              Column()
                .width(16)
                .height(16)
                .borderRadius(8)
                .border({
                  width: this.selectedId === school.id ? 5 : 1,
                  color: this.selectedId === school.id ? $r('app.color.accent') : $r('app.color.line')
                })
                .backgroundColor($r('app.color.surface'))
              Column() {
                Text(school.name)
                  .fontSize($r('app.float.font_body'))
                  .fontColor($r('app.color.ink'))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(school.city)
                  .fontSize($r('app.float.font_cap'))
                  .fontColor($r('app.color.ink_3'))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .margin({ left: 8 })
            }
            .width('100%')
            .height(48)
            .onClick(() => {
              this.selectedId = school.id;
            })
          }, (school: School) => school.id)
        }
        .width('100%')
      }
      .width('100%')
      .constraintSize({ maxHeight: 240 })
      .scrollBar(BarState.Auto)
    }
    .width('100%')
  }

  private hint(): string {
    const key = this.keyword.trim();
    const found = this.matched(key);
    if (key.length === 0) {
      return `全国 ${this.schools.length} 所院校，点右侧搜索`;
    }
    if (found.length === 0) {
      return '没有找到这所院校';
    }
    const cap = 40;
    if (found.length > cap) {
      return `找到 ${found.length} 所，先显示 ${cap} 所，继续输入校名`;
    }
    return `找到 ${found.length} 所`;
  }

  private shown(): School[] {
    const key = this.keyword.trim();
    const found = this.matched(key);
    const cap = key.length === 0 ? 6 : 40;
    if (found.length > cap) {
      return found.slice(0, cap);
    }
    return found;
  }

  private matched(key: string): School[] {
    const out: School[] = [];
    if (key.length === 0) {
      return this.schools;
    }
    for (let i = 0; i < this.schools.length; i++) {
      const school = this.schools[i];
      if (school.name.indexOf(key) >= 0 || school.city.indexOf(key) >= 0) {
        out.push(school);
      }
    }
    out.sort((a: School, b: School): number => {
      return this.rank(a, key) - this.rank(b, key);
    });
    return out;
  }

  private rank(school: School, key: string): number {
    if (school.name === key) {
      return 0;
    }
    const nameAt = school.name.indexOf(key);
    if (nameAt === 0) {
      return 1;
    }
    if (nameAt > 0) {
      return 10 + nameAt;
    }
    return 200;
  }
}
