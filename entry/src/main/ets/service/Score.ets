import { Checkin } from '../model/Checkin';
import { Pact } from '../model/Pact';
import { LocalMark } from '../viewmodel/PactStore';
import { SavedPact } from './Store';

export class ScoreCard {
  joined: number = 0;
  passed: number = 0;
  failed: number = 0;
  rate: number = 0;
  streak: number = 0;
  spent: number = 0;
  rows: SavedPact[] = [];
}

export class ScoreBook {
  static calc(items: Pact[], saved: SavedPact[], checks: Checkin[], marks: LocalMark[]): ScoreCard {
    const card = new ScoreCard();
    const ids: string[] = [];
    const titles: string[] = [];
    const deposits: number[] = [];
    const states: string[] = [];
    for (let i = 0; i < items.length; i++) {
      const state = items[i].myState;
      if (!ScoreBook.counts(state)) {
        continue;
      }
      ids.push(items[i].id);
      titles.push(items[i].title);
      deposits.push(items[i].deposit);
      states.push(state);
    }
    for (let i = 0; i < saved.length; i++) {
      if (!ScoreBook.counts(saved[i].status)) {
        continue;
      }
      const at = ScoreBook.indexOf(ids, saved[i].pactId);
      if (at < 0) {
        ids.push(saved[i].pactId);
        titles.push(saved[i].title);
        deposits.push(saved[i].deposit);
        states.push(saved[i].status);
      } else if (ScoreBook.rank(saved[i].status) > ScoreBook.rank(states[at])) {
        states[at] = saved[i].status;
        if (saved[i].deposit > 0) {
          deposits[at] = saved[i].deposit;
        }
        if (saved[i].title.length > 0) {
          titles[at] = saved[i].title;
        }
      }
    }
    const done: number[] = [];
    for (let i = 0; i < ids.length; i++) {
      done.push(0);
    }
    const seen: string[] = [];
    const order: string[] = [];
    ScoreBook.absorb(ids, done, seen, order, checks);
    for (let i = 0; i < marks.length; i++) {
      const faux = new Checkin();
      faux.pactId = marks[i].pactId;
      faux.day = marks[i].day;
      faux.result = marks[i].result;
      faux.at = marks[i].at;
      const one: Checkin[] = [];
      one.push(faux);
      ScoreBook.absorb(ids, done, seen, order, one);
    }
    let doneTotal = 0;
    for (let i = 0; i < ids.length; i++) {
      const row = new SavedPact();
      row.pactId = ids[i];
      row.title = titles[i];
      row.deposit = deposits[i];
      row.status = states[i];
      card.rows.push(row);
      card.joined++;
      const capped = done[i] > 7 ? 7 : done[i];
      doneTotal += capped;
      if (states[i] === 'missed') {
        card.failed++;
        card.spent += deposits[i];
      } else if (states[i] === 'checked' || states[i] === 'revived') {
        card.passed++;
      }
    }
    const due = card.joined * 7;
    card.rate = due === 0 ? 0 : Math.floor(doneTotal * 100 / due);
    card.streak = ScoreBook.streakOf(order);
    return card;
  }

  private static counts(state: string): boolean {
    return state === 'joined' || state === 'checked' || state === 'revived' || state === 'missed';
  }

  private static rank(state: string): number {
    if (state === 'missed') {
      return 4;
    }
    if (state === 'revived') {
      return 3;
    }
    if (state === 'checked') {
      return 2;
    }
    if (state === 'joined') {
      return 1;
    }
    return 0;
  }

  private static indexOf(ids: string[], id: string): number {
    for (let i = 0; i < ids.length; i++) {
      if (ids[i] === id) {
        return i;
      }
    }
    return -1;
  }

  private static absorb(ids: string[], done: number[], seen: string[], order: string[], checks: Checkin[]): void {
    for (let i = 0; i < checks.length; i++) {
      const key = `${checks[i].pactId}#${checks[i].day}#${checks[i].result}`;
      if (ScoreBook.indexOf(seen, key) >= 0) {
        continue;
      }
      seen.push(key);
      order.push(checks[i].result);
      const at = ScoreBook.indexOf(ids, checks[i].pactId);
      if (at >= 0 && (checks[i].result === 'pass' || checks[i].result === 'revive' || checks[i].result === 'exempt')) {
        done[at] = done[at] + 1;
      }
    }
  }

  private static streakOf(order: string[]): number {
    let streak = 0;
    for (let i = order.length - 1; i >= 0; i--) {
      if (order[i] !== 'pass' && order[i] !== 'revive' && order[i] !== 'exempt') {
        break;
      }
      streak++;
    }
    return streak;
  }
}
