import { User } from './User';

@Observed
export class Pact {
  id: string = '';
  schoolId: string = '';
  title: string = '';
  type: string = 'morning';
  cover: string = '';
  deposit: number = 0;
  startAt: number = 0;
  endAt: number = 0;
  checkinDeadline: string = '07:15';
  maxMembers: number = 0;
  memberCount: number = 0;
  status: string = 'recruiting';
  creator: User = new User();
  members: User[] = [];
  myState: string = 'none';
  result: string = '';
}
