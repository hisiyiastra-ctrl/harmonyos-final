@Observed
export class User {
  id: string = '';
  nickname: string = '';
  avatar: string = '';
  schoolId: string = '';
  credit: number = 80;

  static of(id: string, nickname: string, schoolId: string, credit: number): User {
    const user = new User();
    user.id = id;
    user.nickname = nickname;
    user.avatar = '';
    user.schoolId = schoolId;
    user.credit = credit;
    return user;
  }
}
