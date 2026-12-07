import { Pact } from '../model/Pact';
import { Campus } from './Campus';

// 首页「下一局」：用今天的打卡时间减去现在，挑还没过点、而且最近的一局。
export class NextUp {
  pact: Pact = new Pact();
  found: boolean = false;
  leftMinutes: number = 0;
  passedAll: boolean = false;
  earliest: string = '';

  static pick(items: Pact[], schoolId: string, nowMs: number): NextUp {
    const result = new NextUp();
    const now = new Date(nowMs);
    const nowMin = now.getHours() * 60 + now.getMinutes();
    let bestAt = -1;
    let bestLeft = 0;
    let earlyAt = -1;
    let earlyMin = 24 * 60;
    for (let i = 0; i < items.length; i++) {
      const item = items[i];
      if (!Campus.same(item.schoolId, schoolId)) {
        continue;
      }
      if (item.status !== 'recruiting' && item.status !== 'running') {
        continue;
      }
      const at = NextUp.minutesOf(item.checkinDeadline);
      if (at < 0) {
        continue;
      }
      if (at < earlyMin) {
        earlyMin = at;
        earlyAt = i;
      }
      const left = at - nowMin;
      if (left >= 0 && (bestAt < 0 || left < bestLeft)) {
        bestAt = i;
        bestLeft = left;
      }
    }
    if (earlyAt >= 0) {
      result.earliest = items[earlyAt].checkinDeadline;
    }
    if (bestAt >= 0) {
      result.found = true;
      result.pact = items[bestAt];
      result.leftMinutes = bestLeft;
      return result;
    }
    result.passedAll = earlyAt >= 0;
    return result;
  }

  static minutesOf(deadline: string): number {
    const parts = deadline.split(':');
    if (parts.length < 2) {
      return -1;
    }
    const hour = Number(parts[0]);
    const minute = Number(parts[1]);
    if (Number.isNaN(hour) || Number.isNaN(minute)) {
      return -1;
    }
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return -1;
    }
    return hour * 60 + minute;
  }

  static leftText(left: number): string {
    if (left <= 0) {
      return '就是现在';
    }
    const hour = Math.floor(left / 60);
    const minute = left % 60;
    if (hour <= 0) {
      return `还有 ${minute} 分`;
    }
    if (minute <= 0) {
      return `还有 ${hour} 小时`;
    }
    return `还有 ${hour} 小时 ${minute} 分`;
  }
}
