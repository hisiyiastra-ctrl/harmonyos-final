import { Pact } from '../model/Pact';
import { Post } from '../model/Post';
import { School } from '../model/School';
import { User } from '../model/User';
import { RankItem } from '../model/RankItem';
import { SchoolCatalog } from './SchoolCatalog';

export class MockData {
  static schools(): School[] {
    return SchoolCatalog.all();
  }

  static users(): User[] {
    return [
      User.of('u1', '王思懿', 'sch_swut', 86),
      User.of('u2', '张三', 'sch_swut', 74),
      User.of('u3', '李四', 'sch_swut', 81),
      User.of('u4', '周周', 'sch_swut', 69),
      User.of('u5', '陈晨', 'sch_rz', 77),
      User.of('u6', '赵六', 'sch_qd', 73)
    ];
  }

  static pacts(): Pact[] {
    const now = Date.now();
    const day = 86400000;
    return [
      MockData.pact('p1', 'sch_swut', '7:15 起床 · 期末冲刺局', 'morning', 20, 5, 8, 'recruiting', 'none', '', '07:15', now, now + 6 * day),
      MockData.pact('p2', 'sch_swut', '图书馆闭馆前 · 专业课', 'study', 30, 6, 6, 'running', 'joined', '', '22:00', now - day, now + 5 * day),
      MockData.pact('p3', 'sch_swut', '操场两圈 · 早操打卡', 'run', 10, 3, 10, 'recruiting', 'none', '', '06:40', now, now + 6 * day),
      MockData.pact('p4', 'sch_swut', '四六级单词 · 21 天', 'exam', 50, 8, 8, 'settled', 'missed', 'partial_fail', '23:00', now - 8 * day, now - day),
      MockData.pact('p5', 'sch_rz', '日照校区 · 早起晨读', 'morning', 20, 4, 8, 'recruiting', 'none', '', '07:00', now, now + 6 * day),
      MockData.pact('p6', 'sch_qd', '青岛校区 · 晚自习', 'study', 20, 2, 6, 'recruiting', 'none', '', '21:30', now, now + 4 * day)
    ];
  }

  static posts(): Post[] {
    const now = Date.now();
    return [
      MockData.post('post1', 'sch_swut', 'shame', '感谢软件工程王思懿同学，请全寝室喝咖啡。', 'u1', 12, false, now - 3600000, 'p4'),
      MockData.post('post2', 'sch_swut', 'treat', '请客券已经送到张三手里，热拿铁还热着。', 'u2', 8, false, now - 7200000, 'p2'),
      MockData.post('post3', 'sch_swut', 'normal', '今天 7:14 打卡，保证金还在。', 'u3', 3, false, now - 86400000, 'p1'),
      MockData.post('post4', 'sch_rz', 'normal', '日照校区晨读局还差 4 个人。', 'u5', 1, false, now - 4000000, 'p5')
    ];
  }

  static ranks(schoolId: string): RankItem[] {
    const rows: RankItem[] = [];
    if (schoolId === 'sch_rz') {
      rows.push(MockData.rank('陈晨', 80, 20));
      rows.push(MockData.rank('林一', 72, 10));
      return rows;
    }
    rows.push(MockData.rank('李四', 92, 0));
    rows.push(MockData.rank('王思懿', 86, 50));
    rows.push(MockData.rank('张三', 74, 20));
    rows.push(MockData.rank('周周', 69, 30));
    return rows;
  }

  private static rank(nickname: string, rate: number, spent: number): RankItem {
    const item = new RankItem();
    item.nickname = nickname;
    item.rate = rate;
    item.spent = spent;
    return item;
  }

  private static takeUsers(count: number, schoolId: string): User[] {
    const pool = MockData.users();
    const same: User[] = [];
    for (let i = 0; i < pool.length; i++) {
      if (pool[i].schoolId === schoolId) {
        same.push(pool[i]);
      }
    }
    const out: User[] = [];
    if (same.length === 0) {
      out.push(User.of('u0', '同学', schoolId, 80));
      return out;
    }
    while (out.length < count) {
      out.push(same[out.length % same.length]);
    }
    return out;
  }

  private static pact(id: string, schoolId: string, title: string, type: string, deposit: number,
    memberCount: number, maxMembers: number, status: string, myState: string, result: string,
    deadline: string, startAt: number, endAt: number): Pact {
    const item = new Pact();
    item.id = id;
    item.schoolId = schoolId;
    item.title = title;
    item.type = type;
    item.cover = '';
    item.deposit = deposit;
    item.startAt = startAt;
    item.endAt = endAt;
    item.checkinDeadline = deadline;
    item.maxMembers = maxMembers;
    item.memberCount = memberCount;
    item.status = status;
    item.creator = MockData.takeUsers(1, schoolId)[0];
    item.members = MockData.takeUsers(memberCount, schoolId);
    item.myState = myState;
    item.result = result;
    return item;
  }

  private static post(id: string, schoolId: string, type: string, content: string, userId: string,
    likes: number, liked: boolean, createdAt: number, pactId: string): Post {
    const item = new Post();
    item.id = id;
    item.schoolId = schoolId;
    item.type = type;
    item.content = content;
    const users = MockData.users();
    item.user = users[0];
    for (let i = 0; i < users.length; i++) {
      if (users[i].id === userId) {
        item.user = users[i];
      }
    }
    item.likes = likes;
    item.liked = liked;
    item.pactId = pactId;
    item.createdAt = createdAt;
    return item;
  }
}
