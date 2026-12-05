import { Pact } from '../model/Pact';
import { Post } from '../model/Post';
import { School } from '../model/School';
import { User } from '../model/User';

interface UserJson {
  id: string;
  nickname: string;
  avatar: string;
  schoolId: string;
  credit: number;
}

interface PactJson {
  id: string;
  schoolId: string;
  title: string;
  type: string;
  cover: string;
  deposit: number;
  startAt: number;
  endAt: number;
  checkinDeadline: string;
  maxMembers: number;
  memberCount: number;
  status: string;
  creator: UserJson;
  members: UserJson[];
  myState: string;
  result: string;
}

interface PostJson {
  id: string;
  schoolId: string;
  type: string;
  content: string;
  user: UserJson;
  likes: number;
  liked: boolean;
  createdAt: number;
  pactId?: string;
}

interface SchoolJson {
  id: string;
  name: string;
  city: string;
}

interface PactEnvelope {
  code: number;
  msg: string;
  data: PactList;
}

interface PactList {
  list: PactJson[];
}

interface PostEnvelope {
  code: number;
  msg: string;
  data: PostList;
}

interface PostList {
  list: PostJson[];
}

interface SchoolEnvelope {
  code: number;
  msg: string;
  data: SchoolList;
}

interface SchoolList {
  list: SchoolJson[];
}

export class Mapper {
  static pacts(text: string): Pact[] {
    const env = JSON.parse(text) as PactEnvelope;
    if (env.code !== 0) {
      throw new Error(env.msg);
    }
    const out: Pact[] = [];
    for (let i = 0; i < env.data.list.length; i++) {
      out.push(Mapper.onePact(env.data.list[i]));
    }
    return out;
  }

  static posts(text: string): Post[] {
    const env = JSON.parse(text) as PostEnvelope;
    if (env.code !== 0) {
      throw new Error(env.msg);
    }
    const out: Post[] = [];
    for (let i = 0; i < env.data.list.length; i++) {
      out.push(Mapper.onePost(env.data.list[i]));
    }
    return out;
  }

  static schools(text: string): School[] {
    const env = JSON.parse(text) as SchoolEnvelope;
    if (env.code !== 0) {
      throw new Error(env.msg);
    }
    const out: School[] = [];
    for (let i = 0; i < env.data.list.length; i++) {
      const row = env.data.list[i];
      out.push(School.of(row.id, row.name, row.city));
    }
    return out;
  }

  private static oneUser(row: UserJson): User {
    const user = User.of(row.id, row.nickname, row.schoolId, row.credit);
    user.avatar = row.avatar;
    return user;
  }

  private static onePact(row: PactJson): Pact {
    const item = new Pact();
    item.id = row.id;
    item.schoolId = row.schoolId;
    item.title = row.title;
    item.type = row.type;
    item.cover = row.cover;
    item.deposit = row.deposit;
    item.startAt = row.startAt;
    item.endAt = row.endAt;
    item.checkinDeadline = row.checkinDeadline;
    item.maxMembers = row.maxMembers;
    item.memberCount = row.memberCount;
    item.status = row.status;
    item.creator = Mapper.oneUser(row.creator);
    const members: User[] = [];
    for (let i = 0; i < row.members.length; i++) {
      members.push(Mapper.oneUser(row.members[i]));
    }
    item.members = members;
    item.myState = row.myState;
    item.result = row.result;
    return item;
  }

  private static onePost(row: PostJson): Post {
    const item = new Post();
    item.id = row.id;
    item.schoolId = row.schoolId;
    item.type = row.type;
    item.content = row.content;
    item.user = Mapper.oneUser(row.user);
    item.likes = row.likes;
    item.liked = row.liked;
    item.createdAt = row.createdAt;
    item.pactId = row.pactId === undefined ? '' : row.pactId;
    return item;
  }
}
