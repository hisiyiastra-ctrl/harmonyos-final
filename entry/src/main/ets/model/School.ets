export class School {
  id: string = '';
  name: string = '';
  city: string = '';

  static of(id: string, name: string, city: string): School {
    const school = new School();
    school.id = id;
    school.name = name;
    school.city = city;
    return school;
  }
}
