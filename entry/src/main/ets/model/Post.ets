import { User } from './User';

@Observed
export class Post {
  id: string = '';
  schoolId: string = '';
  type: string = 'normal';
  content: string = '';
  user: User = new User();
  likes: number = 0;
  liked: boolean = false;
  createdAt: number = 0;
  pactId: string = '';
}
