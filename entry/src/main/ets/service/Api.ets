import { http } from '@kit.NetworkKit';
import { HttpUtil } from './HttpUtil';
import { Mapper } from './Mapper';
import { MockData } from './MockData';
import { Pact } from '../model/Pact';
import { Post } from '../model/Post';
import { School } from '../model/School';

export class Bundle {
  pacts: Pact[] = [];
  posts: Post[] = [];
  offline: boolean = false;
}

export class Api {
  static async loadBundle(): Promise<Bundle> {
    const pair = await Promise.all([
      HttpUtil.request('pacts.json', http.RequestMethod.GET, ''),
      HttpUtil.request('posts.json', http.RequestMethod.GET, '')
    ]);
    const bundle = new Bundle();
    bundle.offline = !pair[0].online || !pair[1].online;
    if (pair[0].online) {
      try {
        bundle.pacts = Mapper.pacts(pair[0].body);
      } catch (e) {
        bundle.pacts = MockData.pacts();
        bundle.offline = true;
      }
    } else {
      bundle.pacts = MockData.pacts();
    }
    if (pair[1].online) {
      try {
        bundle.posts = Mapper.posts(pair[1].body);
      } catch (e) {
        bundle.posts = MockData.posts();
        bundle.offline = true;
      }
    } else {
      bundle.posts = MockData.posts();
    }
    return bundle;
  }

  static async loadSchools(): Promise<School[]> {
    const res = await HttpUtil.request('schools.json', http.RequestMethod.GET, '');
    if (!res.online) {
      return MockData.schools();
    }
    try {
      const remote = Mapper.schools(res.body);
      if (remote.length >= MockData.schools().length) {
        return remote;
      }
      return MockData.schools();
    } catch (e) {
      return MockData.schools();
    }
  }

  static push(path: string, body: string): void {
    HttpUtil.request(path, http.RequestMethod.POST, body).then(() => {
    });
  }

  static ping(path: string, body: string): void {
    Api.push(path, body);
  }
}
