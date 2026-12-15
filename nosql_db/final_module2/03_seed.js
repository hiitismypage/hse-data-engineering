// 03_seed.js - тестовые данные
// генератор псевдослучайных чисел с фиксированным зерном, поэтому данные при каждом запуске одинаковые.

db = db.getSiblingDB("university");
["students", "teachers", "courses", "grades"].forEach(c => db[c].deleteMany({}));

let seed = 20261216;
function rnd() { seed = (seed * 1103515245 + 12345) % 2147483648; return seed / 2147483648; }
function clamp(x) { return Math.max(0, Math.min(10, Math.round(x))); }
const YEAR = "2026/2027";

// преподаватели
const teachers = [
  { full_name: { last: "Соколов",  first: "Андрей", middle: "Игоревич" },   email: "asokolov@hse.ru",  department: "Департамент программной инженерии",     position: "доцент" },
  { full_name: { last: "Лебедева", first: "Марина", middle: "Сергеевна" },  email: "mlebedeva@hse.ru", department: "Департамент анализа данных",            position: "старший преподаватель" },
  { full_name: { last: "Орлов",    first: "Павел",  middle: "Дмитриевич" }, email: "porlov@hse.ru",    department: "Департамент программной инженерии",     position: "преподаватель" },
  { full_name: { last: "Кузнецова", first: "Елена", middle: "Викторовна" }, email: "ekuznetsova@hse.ru", department: "Департамент математики",             position: "профессор" },
  { full_name: { last: "Морозов",  first: "Илья",   middle: "Алексеевич" }, email: "imorozov@hse.ru",  department: "Департамент прикладной экономики",      position: "доцент" },
  { full_name: { last: "Волкова",  first: "Анна",   middle: "Петровна" },   email: "avolkova@hse.ru",  department: "Департамент финансов",                  position: "старший преподаватель" }
];
const tIds = db.teachers.insertMany(teachers).insertedIds;
const T = Object.values(tIds);
function tName(i) { const t = teachers[i].full_name; return t.last + " " + t.first[0] + ". " + t.middle[0] + "."; }

// дисциплины: module - в каком модуле читается, teacher - индекс преподавателя
const courses = [
  { code: "NOSQL", title: "Нереляционные базы данных",                        credits: 5, control_form: "экзамен", programs: ["ИД"],       module: 2, teacher: 0 },
  { code: "SQL",   title: "SQL: моделирование и управление базами данных",    credits: 6, control_form: "экзамен", programs: ["ИД"],       module: 2, teacher: 2 },
  { code: "PYDE",  title: "Python для инженерии данных",                      credits: 5, control_form: "экзамен", programs: ["ИД"],       module: 1, teacher: 1 },
  { code: "DEVT",  title: "Инструменты промышленной разработки",              credits: 3, control_form: "зачет",   programs: ["ИД"],       module: 1, teacher: 2 },
  { code: "PROB",  title: "Теория вероятностей и математическая статистика",  credits: 4, control_form: "экзамен", programs: ["ИД", "ФЭ"], module: 2, teacher: 3 },
  { code: "ECMT",  title: "Эконометрика",                                     credits: 5, control_form: "экзамен", programs: ["ФЭ"],       module: 2, teacher: 4 },
  { code: "FINM",  title: "Финансовые рынки",                                 credits: 4, control_form: "зачет",   programs: ["ФЭ"],       module: 1, teacher: 5 }
];
const weights = { "домашнее задание": 0.4, "тест": 0.2, "экзамен": 0.4 };
courses.forEach(c => {
  const doc = { code: c.code, title: c.title, credits: NumberInt(c.credits), control_form: c.control_form, programs: c.programs, weights: weights };
  c._id = db.courses.insertOne(doc).insertedId;
});

// студенты
const programs = {
  "ИД": { faculty: "Факультет компьютерных наук",   program: { code: "ИД", title: "Инженерия данных",     level: "магистратура" } },
  "ФЭ": { faculty: "Факультет экономических наук",  program: { code: "ФЭ", title: "Финансовая экономика", level: "магистратура" } }
};
const groups = [ { name: "ИД-1-26", prog: "ИД", size: 12 }, { name: "ИД-2-26", prog: "ИД", size: 12 }, { name: "ФЭ-1-26", prog: "ФЭ", size: 10 } ];
const male   = [["Иванов","Алексей"],["Смирнов","Дмитрий"],["Попов","Максим"],["Васильев","Артем"],["Новиков","Кирилл"],["Федоров","Егор"],["Михайлов","Никита"],["Алексеев","Роман"],["Яковлев","Глеб"],["Григорьев","Тимур"],["Степанов","Денис"],["Николаев","Олег"],["Захаров","Матвей"],["Зайцев","Иван"],["Павлов","Сергей"],["Семенов","Антон"],["Голубев","Владимир"]];
const female = [["Петрова","Мария"],["Козлова","Анастасия"],["Белова","Дарья"],["Тарасова","Полина"],["Комарова","Софья"],["Орлова","Виктория"],["Киселева","Алиса"],["Макарова","Екатерина"],["Андреева","Вероника"],["Ковалева","Ульяна"],["Ильина","Арина"],["Гусева","Валерия"],["Титова","Ксения"],["Кудрявцева","Юлия"],["Баранова","Ольга"],["Куликова","Евгения"],["Сорокина","Алина"]];
const middleM = ["Андреевич","Сергеевич","Олегович","Игоревич","Павлович"], middleF = ["Андреевна","Сергеевна","Олеговна","Игоревна","Павловна"];

const students = [];
let n = 0, mi = 0, fi = 0;
groups.forEach(g => {
  for (let k = 0; k < g.size; k++) {
    n++;
    const isF = n % 2 === 0;
    const [last, first] = isF ? female[fi++] : male[mi++];
    const middle = isF ? middleF[n % 5] : middleM[n % 5];
    const rb = "26" + g.prog + String(n).padStart(3, "0");
    const p = programs[g.prog];
    const s = {
      record_book: rb,
      full_name: { last: last, first: first, middle: middle },
      email: "s" + rb.slice(0, 2) + String(n).padStart(3, "0") + "@edu.hse.ru",
      faculty: p.faculty, program: p.program, group: g.name,
      admission_year: NumberInt(2026),
      status: (n === 7) ? "академический отпуск" : "учится"
    };
    s._id = db.students.insertOne(s).insertedId;
    s.ability = 3 + rnd() * 6.5;           // уровень студента, только для генерации
    s.short = last + " " + first[0] + ". " + middle[0] + ".";
    students.push(s);
  }
});

// оценки
const grades = [];
function grade(s, c, type, attempt, score, date) {
  grades.push({
    student: { _id: s._id, record_book: s.record_book, name: s.short, group: s.group, faculty: s.faculty },
    course:  { _id: c._id, code: c.code, title: c.title },
    teacher: { _id: T[c.teacher], name: tName(c.teacher) },
    academic_year: YEAR, module: NumberInt(c.module),
    control_type: type, attempt: NumberInt(attempt), score: NumberInt(score), graded_at: date
  });
}
students.forEach(s => {
  courses.filter(c => c.programs.includes(s.program.code)).forEach(c => {
    if (s.status === "академический отпуск" && c.module === 2) return;   // ушел в академ после 1 модуля
    const m = c.module === 1 ? 9 : 11;                                   // месяц сессии (в JS с нуля): 9 - октябрь, 11 - декабрь
    const hw   = clamp(s.ability + 1 + (rnd() - 0.5) * 3);
    const test = clamp(s.ability + (rnd() - 0.5) * 4);
    let exam   = clamp(s.ability - 0.5 + (rnd() - 0.5) * 4);
    grade(s, c, "домашнее задание", 1, hw,   new Date(2026, m - 1, 20));
    grade(s, c, "тест",             1, test, new Date(2026, m - 1, 27));
    grade(s, c, "экзамен",          1, exam, new Date(2026, m, 5));
    let total = clamp(hw * 0.4 + test * 0.2 + exam * 0.4);
    grade(s, c, "итоговая", 1, total, new Date(2026, m, 6));
    // пересдача для тех, кто получил итоговую ниже 4
    if (total < 4 && rnd() < 0.6) {
      exam  = clamp(exam + 2 + rnd() * 3);
      total = clamp(hw * 0.4 + test * 0.2 + exam * 0.4);
      grade(s, c, "экзамен",  2, exam,  new Date(2026, m, 12));
      grade(s, c, "итоговая", 2, total, new Date(2026, m, 13));
    }
  });
});
db.grades.insertMany(grades);

print("teachers: " + db.teachers.countDocuments());
print("courses:  " + db.courses.countDocuments());
print("students: " + db.students.countDocuments());
print("grades:   " + db.grades.countDocuments());
