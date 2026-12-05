import { common } from '@kit.AbilityKit';
import { preferences, relationalStore } from '@kit.ArkData';
import { Constants } from '../common/Constants';
import { Checkin } from '../model/Checkin';
import { Pact } from '../model/Pact';

export class SavedPact {
  pactId: string = '';
  title: string = '';
  deposit: number = 0;
  status: string = '';
  joinedAt: number = 0;
}

export class SavedPost {
  postId: string = '';
  title: string = '';
  pactId: string = '';
  savedAt: number = 0;
}

interface VisitJson {
  pactId: string;
  title: string;
  at: number;
}

export class SavedVisit {
  pactId: string = '';
  title: string = '';
  at: number = 0;
}

export class CommentNote {
  id: string = '';
  postId: string = '';
  nickname: string = '';
  content: string = '';
  createdAt: number = 0;
}

export class Store {
  private static pref: preferences.Preferences | null = null;
  private static rdb: relationalStore.RdbStore | null = null;

  static async init(ctx: common.UIAbilityContext): Promise<void> {
    const options: preferences.Options = { name: Constants.PREF_NAME };
    Store.pref = await preferences.getPreferences(ctx, options);
    const config: relationalStore.StoreConfig = {
      name: Constants.DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };
    Store.rdb = await relationalStore.getRdbStore(ctx, config);
    await Store.rdb.executeSql(
      'CREATE TABLE IF NOT EXISTS my_pacts (pactId TEXT PRIMARY KEY, title TEXT, deposit INTEGER, status TEXT, joinedAt INTEGER)');
    await Store.rdb.executeSql(
      'CREATE TABLE IF NOT EXISTS checkins (id INTEGER PRIMARY KEY AUTOINCREMENT, pactId TEXT, day INTEGER, time INTEGER, result TEXT)');
    await Store.rdb.executeSql(
      'CREATE TABLE IF NOT EXISTS fav_posts (postId TEXT PRIMARY KEY, title TEXT, pactId TEXT, savedAt INTEGER)');
    try {
      await Store.rdb.executeSql('ALTER TABLE fav_posts ADD COLUMN pactId TEXT');
    } catch (e) {
      // 老库已经有这一列时会失败，忽略即可
    }
    await Store.rdb.executeSql(
      'CREATE TABLE IF NOT EXISTS comments (id INTEGER PRIMARY KEY AUTOINCREMENT, postId TEXT, nickname TEXT, content TEXT, createdAt INTEGER)');
    await Store.seedCheckins();
  }

  static async savePact(pact: Pact): Promise<void> {
    const db = Store.rdb;
    if (db === null) {
      return;
    }
    const look = new relationalStore.RdbPredicates('my_pacts');
    look.equalTo('pactId', pact.id);
    const found = await db.query(look);
    const exists = found.rowCount > 0;
    found.close();
    const bucket: relationalStore.ValuesBucket = {
      'pactId': pact.id,
      'title': pact.title,
      'deposit': pact.deposit,
      'status': pact.myState,
      'joinedAt': Date.now()
    };
    if (exists) {
      const update = new relationalStore.RdbPredicates('my_pacts');
      update.equalTo('pactId', pact.id);
      await db.update(bucket, update);
    } else {
      await db.insert('my_pacts', bucket);
    }
  }

  static async myPacts(): Promise<SavedPact[]> {
    const out: SavedPact[] = [];
    const db = Store.rdb;
    if (db === null) {
      return out;
    }
    const predicates = new relationalStore.RdbPredicates('my_pacts');
    const rs = await db.query(predicates);
    while (rs.goToNextRow()) {
      const row = new SavedPact();
      row.pactId = rs.getString(rs.getColumnIndex('pactId'));
      row.title = rs.getString(rs.getColumnIndex('title'));
      row.deposit = rs.getLong(rs.getColumnIndex('deposit'));
      row.status = rs.getString(rs.getColumnIndex('status'));
      row.joinedAt = rs.getLong(rs.getColumnIndex('joinedAt'));
      out.push(row);
    }
    rs.close();
    return out;
  }

  static async checkins(pactId: string): Promise<Checkin[]> {
    const out: Checkin[] = [];
    const db = Store.rdb;
    if (db === null) {
      return out;
    }
    const predicates = new relationalStore.RdbPredicates('checkins');
    predicates.equalTo('pactId', pactId);
    const rs = await db.query(predicates);
    while (rs.goToNextRow()) {
      const row = new Checkin();
      row.id = `${rs.getLong(rs.getColumnIndex('id'))}`;
      row.pactId = rs.getString(rs.getColumnIndex('pactId'));
      row.day = rs.getLong(rs.getColumnIndex('day'));
      row.at = rs.getLong(rs.getColumnIndex('time'));
      row.result = rs.getString(rs.getColumnIndex('result'));
      out.push(row);
    }
    rs.close();
    return out;
  }

  static async everyCheckin(): Promise<Checkin[]> {
    const out: Checkin[] = [];
    const db = Store.rdb;
    if (db === null) {
      return out;
    }
    const predicates = new relationalStore.RdbPredicates('checkins');
    predicates.orderByAsc('time');
    const rs = await db.query(predicates);
    while (rs.goToNextRow()) {
      const row = new Checkin();
      row.id = `${rs.getLong(rs.getColumnIndex('id'))}`;
      row.pactId = rs.getString(rs.getColumnIndex('pactId'));
      row.day = rs.getLong(rs.getColumnIndex('day'));
      row.at = rs.getLong(rs.getColumnIndex('time'));
      row.result = rs.getString(rs.getColumnIndex('result'));
      out.push(row);
    }
    rs.close();
    return out;
  }

  static async addCheckin(pactId: string, day: number, result: string): Promise<void> {
    const db = Store.rdb;
    if (db === null) {
      return;
    }
    const bucket: relationalStore.ValuesBucket = {
      'pactId': pactId,
      'day': day,
      'time': Date.now(),
      'result': result
    };
    await db.insert('checkins', bucket);
  }

  static async saveFav(postId: string, title: string, pactId: string): Promise<void> {
    const db = Store.rdb;
    if (db === null) {
      return;
    }
    const look = new relationalStore.RdbPredicates('fav_posts');
    look.equalTo('postId', postId);
    const found = await db.query(look);
    const exists = found.rowCount > 0;
    found.close();
    if (exists) {
      const del = new relationalStore.RdbPredicates('fav_posts');
      del.equalTo('postId', postId);
      await db.delete(del);
      return;
    }
    const bucket: relationalStore.ValuesBucket = {
      'postId': postId,
      'title': title,
      'pactId': pactId,
      'savedAt': Date.now()
    };
    await db.insert('fav_posts', bucket);
  }

  static async favs(): Promise<SavedPost[]> {
    const out: SavedPost[] = [];
    const db = Store.rdb;
    if (db === null) {
      return out;
    }
    const rs = await db.query(new relationalStore.RdbPredicates('fav_posts'));
    while (rs.goToNextRow()) {
      const row = new SavedPost();
      row.postId = rs.getString(rs.getColumnIndex('postId'));
      row.title = rs.getString(rs.getColumnIndex('title'));
      const pactCol = rs.getColumnIndex('pactId');
      row.pactId = pactCol >= 0 ? rs.getString(pactCol) : '';
      row.savedAt = rs.getLong(rs.getColumnIndex('savedAt'));
      out.push(row);
    }
    rs.close();
    return out;
  }

  static async isFav(postId: string): Promise<boolean> {
    const db = Store.rdb;
    if (db === null) {
      return false;
    }
    const predicates = new relationalStore.RdbPredicates('fav_posts');
    predicates.equalTo('postId', postId);
    const rs = await db.query(predicates);
    const exists = rs.rowCount > 0;
    rs.close();
    return exists;
  }

  static async comments(postId: string): Promise<CommentNote[]> {
    const out: CommentNote[] = [];
    const db = Store.rdb;
    if (db === null) {
      return out;
    }
    const predicates = new relationalStore.RdbPredicates('comments');
    predicates.equalTo('postId', postId);
    predicates.orderByAsc('createdAt');
    const rs = await db.query(predicates);
    while (rs.goToNextRow()) {
      const row = new CommentNote();
      row.id = `${rs.getLong(rs.getColumnIndex('id'))}`;
      row.postId = rs.getString(rs.getColumnIndex('postId'));
      row.nickname = rs.getString(rs.getColumnIndex('nickname'));
      row.content = rs.getString(rs.getColumnIndex('content'));
      row.createdAt = rs.getLong(rs.getColumnIndex('createdAt'));
      out.push(row);
    }
    rs.close();
    return out;
  }

  static async addComment(postId: string, nickname: string, content: string): Promise<void> {
    const db = Store.rdb;
    if (db === null) {
      return;
    }
    const bucket: relationalStore.ValuesBucket = {
      'postId': postId,
      'nickname': nickname,
      'content': content,
      'createdAt': Date.now()
    };
    await db.insert('comments', bucket);
  }

  static async visits(): Promise<SavedVisit[]> {
    const pref = Store.pref;
    if (pref === null) {
      return [];
    }
    const raw = await pref.get('browseVisits', '[]');
    let text = '[]';
    if (typeof raw === 'string') {
      text = raw;
    }
    return Store.parseVisits(text);
  }

  static async rememberVisit(pactId: string, title: string): Promise<void> {
    const pref = Store.pref;
    if (pref === null || pactId.length === 0) {
      return;
    }
    const old = await Store.visits();
    const row = new SavedVisit();
    row.pactId = pactId;
    row.title = title;
    row.at = Date.now();
    const next: SavedVisit[] = [];
    next.push(row);
    for (let i = 0; i < old.length; i++) {
      if (old[i].pactId !== pactId && next.length < 20) {
        next.push(old[i]);
      }
    }
    await pref.put('browseVisits', JSON.stringify(next));
    await pref.flush();
  }

  static async clearVisits(): Promise<void> {
    const pref = Store.pref;
    if (pref === null) {
      return;
    }
    await pref.put('browseVisits', '[]');
    await pref.flush();
  }

  static async history(): Promise<string[]> {
    const pref = Store.pref;
    if (pref === null) {
      return [];
    }
    const raw = await pref.get('searchHistory', '[]');
    let text = '[]';
    if (typeof raw === 'string') {
      text = raw;
    }
    return Store.parseList(text);
  }

  static async pushHistory(keyword: string): Promise<void> {
    const pref = Store.pref;
    const word = keyword.trim();
    if (pref === null || word.length === 0) {
      return;
    }
    const old = await Store.history();
    const next: string[] = [];
    next.push(word);
    for (let i = 0; i < old.length; i++) {
      if (old[i] !== word && next.length < 10) {
        next.push(old[i]);
      }
    }
    await pref.put('searchHistory', JSON.stringify(next));
    await pref.flush();
  }

  private static parseVisits(raw: string): SavedVisit[] {
    const out: SavedVisit[] = [];
    try {
      const data = JSON.parse(raw) as Object;
      if (!Array.isArray(data)) {
        return out;
      }
      const list = data as Object[];
      for (let i = 0; i < list.length; i++) {
        const item = list[i] as VisitJson;
        if (item.pactId === undefined || item.pactId.length === 0) {
          continue;
        }
        const row = new SavedVisit();
        row.pactId = item.pactId;
        row.title = item.title === undefined ? '' : item.title;
        row.at = item.at === undefined ? 0 : item.at;
        out.push(row);
      }
    } catch (e) {
      return out;
    }
    return out;
  }

  private static parseList(raw: string): string[] {
    const out: string[] = [];
    try {
      const data = JSON.parse(raw) as Object;
      if (Array.isArray(data)) {
        const list = data as Object[];
        for (let i = 0; i < list.length; i++) {
          out.push(String(list[i]));
        }
      }
    } catch (e) {
      return out;
    }
    return out;
  }

  private static async seedCheckins(): Promise<void> {
    const db = Store.rdb;
    if (db === null) {
      return;
    }
    const predicates = new relationalStore.RdbPredicates('checkins');
    predicates.equalTo('pactId', 'p2');
    const rs = await db.query(predicates);
    const count = rs.rowCount;
    rs.close();
    if (count > 0) {
      return;
    }
    await Store.addCheckin('p2', 1, 'pass');
    await Store.addCheckin('p2', 2, 'pass');
  }
}
