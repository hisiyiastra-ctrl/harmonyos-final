import { Pact } from '../model/Pact';

// 全组只认这一道门。库存可以有各校数据，页面只问 same，换学校不用重新请求。
export class Campus {
  static same(rowSchool: string, mine: string): boolean {
    if (mine.length === 0) {
      return false;
    }
    return rowSchool === mine;
  }

  static countPacts(items: Pact[], mine: string): number {
    let total = 0;
    for (let i = 0; i < items.length; i++) {
      if (Campus.same(items[i].schoolId, mine)) {
        total++;
      }
    }
    return total;
  }
}
