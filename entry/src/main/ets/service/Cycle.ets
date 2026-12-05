export class Cycle {
  static day(): number {
    return new Date().getDate();
  }

  static covers(start: number, end: number, day: number): boolean {
    if (start < 1 || end < 1 || start > 31 || end > 31) {
      return false;
    }
    if (start <= end) {
      return day >= start && day <= end;
    }
    return day >= start || day <= end;
  }

  static female(): boolean {
    const gender = AppStorage.get<string>('gender');
    return gender !== undefined && gender === 'female';
  }

  static inWindow(): boolean {
    const start = AppStorage.get<number>('periodStart');
    const end = AppStorage.get<number>('periodEnd');
    return Cycle.covers(start === undefined ? 0 : start, end === undefined ? 0 : end, Cycle.day());
  }

  static proofReady(): boolean {
    const uri = AppStorage.get<string>('proofUri');
    return uri !== undefined && uri.length > 0;
  }

  static vigorous(type: string): boolean {
    return type === 'run';
  }

  static blocksSport(): boolean {
    if (!Cycle.female() || !Cycle.inWindow() || !Cycle.proofReady()) {
      return false;
    }
    const block = AppStorage.get<boolean>('blockSport');
    return block === undefined ? true : block;
  }

  static exemptsToday(): boolean {
    if (!Cycle.female() || !Cycle.inWindow() || !Cycle.proofReady()) {
      return false;
    }
    const stay = AppStorage.get<boolean>('stayActive');
    return stay === undefined ? false : !stay;
  }
}
