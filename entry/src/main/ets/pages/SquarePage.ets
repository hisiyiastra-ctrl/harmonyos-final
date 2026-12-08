import { Post } from '../model/Post';
import { LocalComment, PactStore } from '../viewmodel/PactStore';
import { Api } from '../service/Api';
import { CommentNote, Store } from '../service/Store';
import { User } from '../model/User';
import { EmptyView } from '../components/EmptyView';
import { SkeletonList } from '../components/SkeletonList';
import { showToast } from '../utils/Toast';
import { WeatherChip } from '../components/WeatherChip';

@Component
struct PostCard {
  // @ObjectLink：点赞只刷新这一行
  @ObjectLink post: Post;
  @Prop index: number = 0;
  // @State：是否已收藏，收藏写入 RDB 后只改这一张
  @StorageLink('pactStore') store: PactStore = new PactStore();
  @State saved: boolean = false;
  @State press: string = '';
  // @State：入场动画
  @State shown: boolean = false;
  onComment: (postId: string) => void = () => {};

  aboutToAppear(): void {
    this.saved = this.store.hasFav(this.post.id);
    Store.isFav(this.post.id).then((yes: boolean) => {
      if (yes) {
        this.saved = true;
        this.store.keepFav(this.post.id, this.post.content, this.post.pactId);
      }
    });
    setTimeout(() => {
      this.shown = true;
    }, this.index * 40);
  }

  build() {
    Column() {
      if (this.post.type === 'treat') {
        Text($r('app.string.treat_banner'))
          .fontSize($r('app.float.font_cap'))
          .fontColor($r('app.color.gold'))
          .width('100%')
          .padding(8)
          .backgroundColor($r('app.color.gold_soft'))
      }
      if (this.post.type === 'shame') {
        Text($r('app.string.shame_banner'))
          .fontSize($r('app.float.font_cap'))
          .fontColor($r('app.color.danger'))
          .width('100%')
          .padding(8)
          .backgroundColor($r('app.color.danger_soft'))
      }
      Column() {
        Row() {
          Text(this.kind())
            .fontSize($r('app.float.font_cap'))
            .fontColor($r('app.color.ink_2'))
          Blank()
          Text(this.post.user.nickname)
            .fontSize($r('app.float.font_cap'))
            .fontColor($r('app.color.ink_3'))
        }
        .width('100%')
        Text(this.post.content)
          .fontSize($r('app.float.font_body'))
          .fontColor($r('app.color.ink'))
          .margin({ top: 8 })
        Row() {
          Row() {
            Column()
              .width(8)
              .height(8)
              .borderRadius(4)
              .backgroundColor(this.post.liked ? $r('app.color.accent') : $r('app.color.ink_3'))
            Text(this.post.liked ? $r('app.string.liked') : $r('app.string.like'))
              .fontSize($r('app.float.font_cap'))
              .fontColor(this.post.liked ? $r('app.color.accent') : $r('app.color.ink_2'))
              .margin({ left: 6 })
            Text(`${this.post.likes}`)
              .fontSize($r('app.float.font_cap'))
              .fontColor($r('app.color.ink'))
              .margin({ left: 6 })
          }
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .borderRadius($r('app.float.pill_radius'))
          .backgroundColor(this.post.liked ? $r('app.color.accent_soft') : $r('app.color.paper_deep'))
          .scale(this.chipScale('like'))
          .rotate({ angle: this.press === 'like' ? -6 : 0 })
          .animation({ duration: 160, curve: Curve.EaseOut })
          .onTouch((event: TouchEvent) => this.touch('like', event))
          .onClick(() => this.like())
          Row() {
            Text($r('app.string.comment'))
              .fontSize($r('app.float.font_cap'))
              .fontColor($r('app.color.ink'))
          }
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .margin({ left: 8 })
          .borderRadius($r('app.float.pill_radius'))
          .backgroundColor($r('app.color.surface'))
          .border({ width: 1, color: $r('app.color.line') })
          .scale(this.chipScale('comment'))
          .rotate({ angle: this.press === 'comment' ? -6 : 0 })
          .animation({ duration: 160, curve: Curve.EaseOut })
          .onTouch((event: TouchEvent) => this.touch('comment', event))
          .onClick(() => this.onComment(this.post.id))
          Text('删除')
            .fontSize($r('app.float.font_cap'))
            .fontColor($r('app.color.ink_3'))
            .margin({ left: 8 })
            .onClick(() => this.removePost())
          Blank()
          Row() {
            Column()
              .width(8)
              .height(12)
              .borderRadius({ topLeft: 2, topRight: 2 })
              .backgroundColor(this.saved ? $r('app.color.accent') : $r('app.color.ink_3'))
            Text(this.saved ? $r('app.string.fav_on') : $r('app.string.fav'))
              .fontSize($r('app.float.font_cap'))
              .fontColor(this.saved ? $r('app.color.accent') : $r('app.color.ink_2'))
              .margin({ left: 6 })
          }
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .borderRadius($r('app.float.pill_radius'))
          .backgroundColor(this.saved ? $r('app.color.accent_soft') : $r('app.color.surface'))
          .border({ width: 1, color: this.saved ? $r('app.color.accent') : $r('app.color.line') })
          .scale(this.chipScale('fav'))
          .rotate({ angle: this.press === 'fav' ? -6 : 0 })
          .animation({ duration: 160, curve: Curve.EaseOut })
          .onTouch((event: TouchEvent) => this.touch('fav', event))
          .onClick(() => this.fav())
        }
        .width('100%')
        .margin({ top: 12 })
      }
      .padding(16)
    }
    .width('100%')
    .backgroundColor($r('app.color.surface'))
    .borderRadius($r('app.float.card_radius'))
    .border({ width: 1, color: $r('app.color.line') })
    .opacity(this.shown ? 1 : 0)
    .translate({ y: this.shown ? 0 : 8 })
    .scale(this.post.type === 'shame' && !this.shown ? { x: 1.08, y: 1.08 } : { x: 1, y: 1 })
    .animation({ duration: 300, curve: Curve.EaseOut })
  }

  private kind(): Resource {
    if (this.post.type === 'shame') {
      return $r('app.string.shame_banner');
    }
    if (this.post.type === 'treat') {
      return $r('app.string.treat_banner');
    }
    return $r('app.string.daily_banner');
  }

  private chipScale(name: string): ScaleOptions {
    if (this.press === name) {
      return { x: 0.94, y: 0.94 };
    }
    return { x: 1, y: 1 };
  }

  private touch(name: string, event: TouchEvent): void {
    if (event.type === TouchType.Down) {
      this.press = name;
    } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      this.press = '';
    }
  }

  private removePost(): void {
    const id = this.post.id;
    const next: Post[] = [];
    for (let i = 0; i < this.store.posts.length; i++) {
      if (this.store.posts[i].id !== id) {
        next.push(this.store.posts[i]);
      }
    }
    this.store.posts = next;
    Api.push('post-delete.json', `{"id":"${id}"}`);
    const version = AppStorage.get<number>('dataVersion');
    AppStorage.setOrCreate('dataVersion', (version === undefined ? 0 : version) + 1);
  }

  private like(): void {
    if (this.post.liked) {
      this.post.liked = false;
      this.post.likes = this.post.likes > 0 ? this.post.likes - 1 : 0;
    } else {
      this.post.liked = true;
      this.post.likes += 1;
    }
    Api.push('like.json', `{"id":"${this.post.id}","likes":${this.post.likes}}`);
  }

  private fav(): void {
    this.saved = this.store.toggleFav(this.post.id, this.post.content, this.post.pactId);
    showToast(this.saved ? $r('app.string.fav_ok') : $r('app.string.unfav_ok'));
    const version = AppStorage.get<number>('dataVersion');
    AppStorage.setOrCreate('dataVersion', (version === undefined ? 0 : version) + 1);
    Store.saveFav(this.post.id, this.post.content, this.post.pactId);
  }
}

@Component
export struct SquareContent {
  // @StorageLink：只看本校动态
  @StorageLink('schoolId') schoolId: string = '';
  @StorageLink('nickname') nickname: string = '';
  @StorageLink('pactStore') store: PactStore = new PactStore();
  @StorageLink('dataVersion') dataVersion: number = 0;
  // @State：发布框
  @State draft: string = '';
  @State commenting: boolean = false;
  @State commentPostId: string = '';
  @State commentDraft: string = '';
  @State commentLines: CommentNote[] = [];

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
    Column() {
      Row() {
        Text($r('app.string.square_title'))
          .fontSize($r('app.float.font_h1'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ink'))
          .layoutWeight(1)
        WeatherChip()
      }
      .width('100%')
      .padding({ left: 20, right: 16, top: 12 })
      .alignItems(VerticalAlign.Center)
      Row() {
        TextInput({ text: this.draft, placeholder: $r('app.string.post_hint') })
          .layoutWeight(1)
          .height(44)
          .placeholderColor($r('app.color.ink_3'))
          .backgroundColor($r('app.color.surface'))
          .borderRadius($r('app.float.btn_radius'))
          .border({ width: 1, color: $r('app.color.line') })
          .onChange((value: string) => {
            this.draft = value;
          })
        Text($r('app.string.post_send'))
          .fontSize($r('app.float.font_sub'))
          .fontColor($r('app.color.surface'))
          .backgroundColor($r('app.color.accent'))
          .borderRadius($r('app.float.tag_radius'))
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .margin({ left: 8 })
          .onClick(() => this.publish())
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12 })
      if (!this.store.loaded) {
        SkeletonList()
      } else if (this.rows().length === 0) {
        EmptyView({ mode: 'post' })
      } else {
        List({ space: 12 }) {
          ForEach(this.rows(), (item: Post, index: number) => {
            ListItem() {
              PostCard({
                post: item,
                index: index,
                onComment: (postId: string): void => this.openComments(postId)
              })
            }
          }, (item: Post) => item.id)
        }
        .layoutWeight(1)
        .padding({ left: 20, right: 20, top: 12, bottom: 120 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.paper'))

    if (this.commenting) {
      this.commentSheet()
    }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  commentSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.ink'))
        .opacity(0.35)
        .onClick(() => {
          this.commenting = false;
        })
      Column() {
        Column()
          .width(40)
          .height(4)
          .borderRadius(2)
          .backgroundColor($r('app.color.line'))
          .margin({ top: 12 })
        Text($r('app.string.comment_title'))
          .fontSize($r('app.float.font_h2'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.ink'))
          .width('100%')
          .margin({ top: 16 })
        if (this.commentLines.length === 0) {
          Text($r('app.string.comment_empty'))
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.ink_3'))
            .width('100%')
            .margin({ top: 16 })
        }
        List({ space: 12 }) {
          ForEach(this.commentLines, (line: CommentNote) => {
            ListItem() {
              Column() {
                Text(line.nickname)
                  .fontSize($r('app.float.font_cap'))
                  .fontColor($r('app.color.ink_3'))
                Text(line.content)
                  .fontSize($r('app.float.font_body'))
                  .fontColor($r('app.color.ink'))
                  .margin({ top: 4 })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
            }
          }, (line: CommentNote) => line.id)
        }
        .layoutWeight(1)
        .width('100%')
        .margin({ top: 12 })
        Row() {
          TextInput({ text: this.commentDraft, placeholder: $r('app.string.comment_hint') })
            .layoutWeight(1)
            .height(44)
            .placeholderColor($r('app.color.ink_3'))
            .backgroundColor($r('app.color.paper'))
            .borderRadius($r('app.float.btn_radius'))
            .onChange((value: string) => {
              this.commentDraft = value;
            })
          Text($r('app.string.comment_send'))
            .fontSize($r('app.float.font_sub'))
            .fontColor($r('app.color.surface'))
            .backgroundColor($r('app.color.accent'))
            .borderRadius($r('app.float.tag_radius'))
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .margin({ left: 8 })
            .onClick(() => this.sendComment())
        }
        .width('100%')
        .margin({ top: 12, bottom: 8 })
      }
      .width('100%')
      .height(460)
      .padding({ left: 20, right: 20, bottom: 88 })
      .backgroundColor($r('app.color.surface'))
      .borderRadius({ topLeft: 28, topRight: 28 })
    }
    .width('100%')
    .height('100%')
  }

  private openComments(postId: string): void {
    this.commentPostId = postId;
    this.commentDraft = '';
    this.commenting = true;
    this.loadComments();
  }

  private loadComments(): void {
    const local = this.notesFrom(this.store.commentsOf(this.commentPostId));
    this.commentLines = local;
    Store.comments(this.commentPostId).then((rows: CommentNote[]) => {
      const merged: CommentNote[] = [];
      for (let i = 0; i < rows.length; i++) {
        merged.push(rows[i]);
      }
      for (let i = 0; i < local.length; i++) {
        let known = false;
        for (let j = 0; j < rows.length; j++) {
          if (rows[j].content === local[i].content && rows[j].createdAt === local[i].createdAt) {
            known = true;
          }
        }
        if (!known) {
          merged.push(local[i]);
        }
      }
      this.commentLines = merged;
    });
  }

  private notesFrom(rows: LocalComment[]): CommentNote[] {
    const out: CommentNote[] = [];
    for (let i = 0; i < rows.length; i++) {
      const line = new CommentNote();
      line.id = rows[i].id;
      line.postId = rows[i].postId;
      line.nickname = rows[i].nickname;
      line.content = rows[i].content;
      line.createdAt = rows[i].createdAt;
      out.push(line);
    }
    return out;
  }

  private sendComment(): void {
    const text = this.commentDraft.trim();
    if (text.length === 0) {
      showToast($r('app.string.comment_need'));
      return;
    }
    const name = this.nickname.length > 0 ? this.nickname : '-';
    this.store.addComment(this.commentPostId, name, text);
    this.commentDraft = '';
    this.loadComments();
    showToast($r('app.string.comment_toast'));
    Store.addComment(this.commentPostId, name, text);
  }

  private rows(): Post[] {
    if (this.dataVersion < 0) {
      return [];
    }
    return this.store.filteredPosts(this.schoolId);
  }

  private publish(): void {
    const text = this.draft.trim();
    if (text.length === 0) {
      showToast($r('app.string.post_empty'));
      return;
    }
    const post = new Post();
    post.id = `local-${Date.now()}`;
    post.schoolId = this.schoolId;
    post.type = 'normal';
    post.content = text;
    const name = this.nickname.length > 0 ? this.nickname : '-';
    post.user = User.of('u1', name, this.schoolId, 80);
    post.likes = 0;
    post.liked = false;
    post.createdAt = Date.now();
    const next: Post[] = [];
    next.push(post);
    for (let i = 0; i < this.store.posts.length; i++) {
      next.push(this.store.posts[i]);
    }
    this.store.posts = next;
    this.store.dirty = true;
    this.draft = '';
    Api.push('posts.json', JSON.stringify(post));
    showToast($r('app.string.post_ok'));
    const version = AppStorage.get<number>('dataVersion');
    AppStorage.set('dataVersion', (version === undefined ? 0 : version) + 1);
  }
}
