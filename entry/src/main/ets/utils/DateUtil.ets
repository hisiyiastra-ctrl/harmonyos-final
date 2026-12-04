export class DateUtil {
  static secondsUntil(deadline: string): number {
    const parts = deadline.split(':');
    if (parts.length < 2) {
      return 0;
    }
    const hour = Number(parts[0]);
    const minute = Number(parts[1]);
    if (Number.isNaN(hour) || Number.isNaN(minute)) {
      return 0;
    }
    const now = new Date();
    const target = new Date(now.getFullYear(), now.getMonth(), now.getDate(), hour, minute, 0, 0);
    let diff = Math.floor((target.getTime() - now.getTime()) / 1000);
    if (diff < 0) {
      diff = 0;
    }
    return diff;
  }

  static clock(total: number): string {
    const safe = total < 0 ? 0 : total;
    const h = Math.floor(safe / 3600);
    const m = Math.floor((safe % 3600) / 60);
    const s = safe % 60;
    const hh = h < 10 ? `0${h}` : `${h}`;
    const mm = m < 10 ? `0${m}` : `${m}`;
    const ss = s < 10 ? `0${s}` : `${s}`;
    if (h > 0) {
      return `${hh}:${mm}:${ss}`;
    }
    return `${mm}:${ss}`;
  }

  static pad(n: number): string {
    return n < 10 ? `0${n}` : `${n}`;
  }
}
