// 04_queries.js - типовые запросы к базе university
// запросы сгруппированы по ролям: студент (1-3), преподаватель (4-7), деканат (8-14)

db = db.getSiblingDB("university");
const YEAR = "2026/2027";
function show(title, rows) {
  print("\n=== " + title);
  rows.forEach(r => print(JSON.stringify(r)));
}

// студент

const me = db.students.findOne({ record_book: "26ИД008" }, { _id: 1, full_name: 1, group: 1 });
show("1. Оценки студента 26ИД008 за 2 модуль",
  db.grades.find(
    { "student._id": me._id, academic_year: YEAR, module: 2 },
    { _id: 0, "course.title": 1, control_type: 1, attempt: 1, score: 1 }
  ).sort({ "course.title": 1, graded_at: 1 }).toArray()
);

show("2. Средний итоговый балл студента 26ИД008 по модулям",
  db.grades.aggregate([
    { $match: { "student._id": me._id, academic_year: YEAR, control_type: "итоговая" } },
    { $sort: { attempt: -1 } },
    { $group: { _id: { module: "$module", course: "$course.title" }, score: { $first: "$score" } } },
    { $group: { _id: "$_id.module", avg_score: { $avg: "$score" }, courses: { $sum: 1 } } },
    { $project: { _id: 0, module: "$_id", avg_score: { $round: ["$avg_score", 2] }, courses: 1 } },
    { $sort: { module: 1 } }
  ]).toArray()
);

show("3. Задолженности студента 26ИД008",
  db.grades.aggregate([
    { $match: { "student._id": me._id, academic_year: YEAR, control_type: "итоговая" } },
    { $sort: { attempt: -1 } },
    { $group: { _id: { module: "$module", course: "$course.title" }, score: { $first: "$score" }, attempt: { $first: "$attempt" } } },
    { $match: { score: { $lt: 4 } } },
    { $project: { _id: 0, module: "$_id.module", course: "$_id.course", score: 1, attempts_used: "$attempt" } }
  ]).toArray()
);

// преподаватель

const nosql = db.courses.findOne({ code: "NOSQL" });
const sokolov = db.teachers.findOne({ email: "asokolov@hse.ru" });
const st = db.students.findOne({ record_book: "26ИД003" });

const res4 = db.grades.insertOne({
  student: { _id: st._id, record_book: st.record_book,
             name: st.full_name.last + " " + st.full_name.first[0] + ". " + st.full_name.middle[0] + ".",
             group: st.group, faculty: st.faculty },
  course:  { _id: nosql._id, code: nosql.code, title: nosql.title },
  teacher: { _id: sokolov._id, name: "Соколов А. И." },
  academic_year: YEAR, module: NumberInt(2),
  control_type: "контрольная работа", attempt: NumberInt(1), score: NumberInt(6),
  graded_at: new Date("2026-12-15T12:00:00Z")
});
show("4. Выставлена оценка за контрольную работу", [res4]);

const res5 = db.grades.updateOne(
  { "student._id": st._id, academic_year: YEAR, module: 2, "course._id": nosql._id,
    control_type: "контрольная работа", attempt: 1 },
  [ { $set: {
      history: { $concatArrays: [ { $ifNull: ["$history", []] },
                                  [ { old_score: "$score", changed_at: "$$NOW", reason: "апелляция: пересмотр задачи 3" } ] ] },
      score: NumberInt(7),
      graded_at: "$$NOW"
  } } ]
);
show("5. Оценка исправлена", [res5]);
show("5. Документ после исправления",
  db.grades.find({ _id: res4.insertedId }, { _id: 0, "student.name": 1, control_type: 1, score: 1, history: 1 }).toArray());

show("6. Ведомость ИД-1-26, «Нереляционные базы данных», 2 модуль",
  db.grades.find(
    { "course._id": nosql._id, "student.group": "ИД-1-26", academic_year: YEAR, module: 2, control_type: "итоговая" },
    { _id: 0, "student.record_book": 1, "student.name": 1, attempt: 1, score: 1 }
  ).sort({ "student.name": 1, attempt: 1 }).toArray()
);

show("7. Статистика ИД-1-26 по «Нереляционным базам данных»",
  db.grades.aggregate([
    { $match: { "course._id": nosql._id, "student.group": "ИД-1-26", academic_year: YEAR, module: 2, attempt: 1 } },
    { $group: { _id: "$control_type", avg: { $avg: "$score" }, min: { $min: "$score" }, max: { $max: "$score" },
                count: { $sum: 1 }, failed: { $sum: { $cond: [{ $lt: ["$score", 4] }, 1, 0] } } } },
    { $project: { _id: 0, control_type: "$_id", avg: { $round: ["$avg", 2] }, min: 1, max: 1, count: 1, failed: 1 } },
    { $sort: { control_type: 1 } }
  ]).toArray()
);

// деканат

const FKN = "Факультет компьютерных наук";

show("8. Рейтинг студентов ФКН за 2 модуль (топ-10)",
  db.grades.aggregate([
    { $match: { "student.faculty": FKN, academic_year: YEAR, module: 2, control_type: "итоговая" } },
    { $sort: { attempt: -1 } },
    { $group: { _id: { s: "$student._id", c: "$course._id" }, name: { $first: "$student.name" },
                group: { $first: "$student.group" }, score: { $first: "$score" } } },
    { $group: { _id: "$_id.s", name: { $first: "$name" }, group: { $first: "$group" }, avg: { $avg: "$score" } } },
    { $setWindowFields: { sortBy: { avg: -1 }, output: { rank: { $rank: {} } } } },
    { $sort: { rank: 1, name: 1 } },
    { $limit: 10 },
    { $project: { _id: 0, rank: 1, name: 1, group: 1, avg: { $round: ["$avg", 2] } } }
  ]).toArray()
);

show("9. Должники ФКН, 2026/2027",
  db.grades.aggregate([
    { $match: { "student.faculty": FKN, academic_year: YEAR, control_type: "итоговая" } },
    { $sort: { attempt: -1 } },
    { $group: { _id: { s: "$student._id", c: "$course._id", m: "$module" }, name: { $first: "$student.name" },
                group: { $first: "$student.group" }, course: { $first: "$course.title" },
                score: { $first: "$score" }, attempt: { $first: "$attempt" } } },
    { $match: { score: { $lt: 4 } } },
    { $project: { _id: 0, group: 1, name: 1, module: "$_id.m", course: 1, score: 1, attempt: 1 } },
    { $sort: { group: 1, name: 1 } }
  ]).toArray()
);

show("10. Отличники ФКН за 2 модуль",
  db.grades.aggregate([
    { $match: { "student.faculty": FKN, academic_year: YEAR, module: 2, control_type: "итоговая" } },
    { $group: { _id: "$student._id", name: { $first: "$student.name" }, group: { $first: "$student.group" },
                min_score: { $min: "$score" }, max_attempt: { $max: "$attempt" }, courses: { $sum: 1 } } },
    { $match: { min_score: { $gte: 8 }, max_attempt: 1 } },
    { $project: { _id: 0, name: 1, group: 1, min_score: 1, courses: 1 } },
    { $sort: { group: 1, name: 1 } }
  ]).toArray()
);

show("11. Дисциплины ФКН: средний итоговый балл и доля неудов (1 попытка)",
  db.grades.aggregate([
    { $match: { "student.faculty": FKN, academic_year: YEAR, control_type: "итоговая", attempt: 1 } },
    { $group: { _id: "$course.title", avg: { $avg: "$score" }, n: { $sum: 1 },
                failed: { $sum: { $cond: [{ $lt: ["$score", 4] }, 1, 0] } } } },
    { $project: { _id: 0, course: "$_id", avg: { $round: ["$avg", 2] }, students: "$n",
                  fail_share: { $round: [{ $divide: ["$failed", "$n"] }, 2] } } },
    { $sort: { avg: 1 } }
  ]).toArray()
);

show("12. Оценки, выставленные Соколовым А. И. с 1 декабря",
  db.grades.aggregate([
    { $match: { "teacher._id": sokolov._id, graded_at: { $gte: new Date("2026-12-01") } } },
    { $group: { _id: { course: "$course.title", type: "$control_type" }, n: { $sum: 1 } } },
    { $project: { _id: 0, course: "$_id.course", control_type: "$_id.type", n: 1 } },
    { $sort: { control_type: 1 } }
  ]).toArray()
);

show("13. Список группы ИД-1-26",
  db.students.find({ group: "ИД-1-26" }, { _id: 0, record_book: 1, "full_name.last": 1, "full_name.first": 1, status: 1 })
    .sort({ "full_name.last": 1 }).toArray()
);

const s14 = db.students.findOne({ record_book: "26ИД002" });
const r14a = db.students.updateOne({ _id: s14._id }, { $set: { "full_name.last": "Смирнова" } });
const r14b = db.grades.updateMany({ "student._id": s14._id }, { $set: { "student.name": "Смирнова М. С." } });
show("14. Смена фамилии 26ИД002: карточка и оценки",
  [ { students_modified: r14a.modifiedCount, grades_modified: r14b.modifiedCount } ]);
