import { Pact } from '../model/Pact';
import { Post } from '../model/Post';
import { Campus } from '../service/Campus';

export class LocalMark {
  pactId: string = '';
  day: number = 0;
  result: string = '';
  at: number = 0;
}

export class LocalFav {
  postId: string = '';
  title: string = '';
  pactId: string = '';
  savedAt: number = 0;
}

export class LocalVisit {
  pactId: string = '';
  title: string = '';
  at: number = 0;
}

export class LocalComment {
  id: string = '';
  postId: string = '';
  nickname: string = '';
  content: string = '';
  createdAt: number = 0;
}

@Observed
export class PactStore {
  items: Pact[] = [];
  posts: Post[] = [];
  marks: LocalMark[] = [];
  favs: LocalFav[] = [];
  comments: LocalComment[] = [];
  visits: LocalVisit[] = [];
  loaded: boolean = false;
  offline: boolean = false;
  dirty: boolean = false;

  note(pactId: string, day: number, result: string): void {
    const mark = new LocalMark();
    mark.pactId = pactId;
    mark.day = day;
    mark.result = result;
    mark.at = Date.now();
    const next: LocalMark[] = [];
    for (let i = 0; i < this.marks.length; i++) {
      next.push(this.marks[i]);
    }
    next.push(mark);
    this.marks = next;
  }

  hasFav(postId: string): boolean {
    for (let i = 0; i < this.favs.length; i++) {
      if (this.favs[i].postId === postId) {
        return true;
      }
    }
    return false;
  }

  toggleFav(postId: string, title: string, pactId: string): boolean {
    const next: LocalFav[] = [];
    let removed = false;
    for (let i = 0; i < this.favs.length; i++) {
      if (this.favs[i].postId === postId) {
        removed = true;
      } else {
        next.push(this.favs[i]);
      }
    }
    if (!removed) {
      const row = new LocalFav();
      row.postId = postId;
      row.title = title;
      row.pactId = pactId;
      row.savedAt = Date.now();
      next.push(row);
    }
    this.favs = next;
    return !removed;
  }

  keepFav(postId: string, title: string, pactId: string): void {
    if (this.hasFav(postId)) {
      return;
    }
    const next: LocalFav[] = [];
    for (let i = 0; i < this.favs.length; i++) {
      next.push(this.favs[i]);
    }
    const row = new LocalFav();
    row.postId = postId;
    row.title = title;
    row.pactId = pactId;
    row.savedAt = Date.now();
    next.push(row);
    this.favs = next;
  }

  addComment(postId: string, nickname: string, content: string): void {
    const row = new LocalComment();
    row.id = `c-${Date.now()}`;
    row.postId = postId;
    row.nickname = nickname;
    row.content = content;
    row.createdAt = Date.now();
    const next: LocalComment[] = [];
    for (let i = 0; i < this.comments.length; i++) {
      next.push(this.comments[i]);
    }
    next.push(row);
    this.comments = next;
  }

  commentsOf(postId: string): LocalComment[] {
    const out: LocalComment[] = [];
    for (let i = 0; i < this.comments.length; i++) {
      if (this.comments[i].postId === postId) {
        out.push(this.comments[i]);
      }
    }
    return out;
  }

  filteredPacts(schoolId: string, type: string, keyword: string): Pact[] {
    const out: Pact[] = [];
    const key = keyword.trim();
    for (let i = 0; i < this.items.length; i++) {
      const item = this.items[i];
      if (!Campus.same(item.schoolId, schoolId)) {
        continue;
      }
      if (type.length > 0 && type !== 'all' && item.type !== type) {
        continue;
      }
      if (key.length > 0 && item.title.indexOf(key) < 0) {
        continue;
      }
      out.push(item);
    }
    return out;
  }

  filteredPosts(schoolId: string): Post[] {
    const out: Post[] = [];
    for (let i = 0; i < this.posts.length; i++) {
      if (Campus.same(this.posts[i].schoolId, schoolId)) {
        out.push(this.posts[i]);
      }
    }
    return out;
  }

  remember(pactId: string, title: string): void {
    if (pactId.length === 0) {
      return;
    }
    const row = new LocalVisit();
    row.pactId = pactId;
    row.title = title;
    row.at = Date.now();
    const next: LocalVisit[] = [];
    next.push(row);
    for (let i = 0; i < this.visits.length; i++) {
      if (this.visits[i].pactId !== pactId && next.length < 20) {
        next.push(this.visits[i]);
      }
    }
    this.visits = next;
  }

  clearVisits(): void {
    this.visits = [];
  }

  findPact(id: string): Pact {
    for (let i = 0; i < this.items.length; i++) {
      if (this.items[i].id === id) {
        return this.items[i];
      }
    }
    return new Pact();
  }
}
