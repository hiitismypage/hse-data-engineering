// 05_checks.js - проверка схем, уникальных индексов и планов запросов

db = db.getSiblingDB("university");
const YEAR = "2026/2027";
const s = db.students.findOne({ record_book: "26ИД008" });
const c = db.courses.findOne({ code: "NOSQL" });
const t = db.teachers.findOne({ email: "asokolov@hse.ru" });

function tryInsert(title, coll, doc) {
  try {
    db[coll].insertOne(doc);
    print(title + ": ВСТАВЛЕНО (ошибки нет)");
  } catch (e) {
    let reason = e.codeName || e.code;
    const det = e.errInfo && e.errInfo.details && e.errInfo.details.schemaRulesNotSatisfied;
    if (det) reason += " -> " + JSON.stringify(det).slice(0, 300);
    print(title + ": ОШИБКА " + reason);
  }
}
const base = {
  student: { _id: s._id, record_book: s.record_book, name: "Тарасова П. И.", group: s.group, faculty: s.faculty },
  course:  { _id: c._id, code: c.code, title: c.title },
  teacher: { _id: t._id, name: "Соколов А. И." },
  academic_year: YEAR, module: NumberInt(2), control_type: "тест", attempt: NumberInt(1),
  score: NumberInt(5), graded_at: new Date()
};

print("Проверка схем");
tryInsert("Оценка 11 баллов", "grades", Object.assign({}, base, { control_type: "контрольная работа", score: NumberInt(11) }));
tryInsert("Неизвестный вид контроля", "grades", Object.assign({}, base, { control_type: "реферат" }));
const noTeacher = Object.assign({}, base, { control_type: "контрольная работа" }); delete noTeacher.teacher;
tryInsert("Оценка без преподавателя", "grades", noTeacher);
tryInsert("Студент без группы", "students", { record_book: "26ИД099", full_name: { last: "Тестов", first: "Тест" },
  email: "s26099@edu.hse.ru", faculty: "Факультет компьютерных наук",
  program: { code: "ИД", title: "Инженерия данных", level: "магистратура" }, admission_year: NumberInt(2026), status: "учится" });

print("\nПроверка уникальных индексов");
tryInsert("Повторный тест того же студента", "grades", base);
tryInsert("Студент с существующей зачеткой", "students", { record_book: "26ИД008", full_name: { last: "Дубль", first: "Тест" },
  email: "dubl@edu.hse.ru", faculty: "Факультет компьютерных наук", group: "ИД-1-26",
  program: { code: "ИД", title: "Инженерия данных", level: "магистратура" }, admission_year: NumberInt(2026), status: "учится" });

print("\nПланы запросов (explain)");
function plan(title, cursorOrAgg) {
  const e = cursorOrAgg;
  const st = e.executionStats || (e.stages && e.stages[0].$cursor.executionStats);
  const qp = e.queryPlanner || (e.stages && e.stages[0].$cursor.queryPlanner);
  let stage = qp.winningPlan, idx = [];
  (function walk(p) { if (!p) return; if (p.indexName) idx.push(p.stage + " " + p.indexName);
    if (p.stage === "COLLSCAN") idx.push("COLLSCAN"); walk(p.inputStage); walk(p.queryPlan); (p.inputStages || []).forEach(walk); })(stage);
  print(title + ": " + idx.join(" / ") + "; просмотрено документов " + st.totalDocsExamined +
        ", ключей " + st.totalKeysExamined + ", возвращено " + st.nReturned);
}
const q1 = { "student._id": s._id, academic_year: YEAR, module: 2 };
plan("Запрос 1 с индексом", db.grades.find(q1).explain("executionStats"));
plan("Запрос 1 без индекса", db.grades.find(q1).hint({ $natural: 1 }).explain("executionStats"));
const q6 = { "course._id": c._id, "student.group": "ИД-1-26", academic_year: YEAR, module: 2, control_type: "итоговая" };
plan("Запрос 6 с индексом", db.grades.find(q6).explain("executionStats"));
plan("Запрос 6 без индекса", db.grades.find(q6).hint({ $natural: 1 }).explain("executionStats"));
const q9 = { "student.faculty": "Факультет компьютерных наук", academic_year: YEAR, control_type: "итоговая" };
plan("Запрос 9 (стадия $match)", db.grades.find(q9).explain("executionStats"));
plan("Запрос 13", db.students.find({ group: "ИД-1-26" }).sort({ "full_name.last": 1 }).explain("executionStats"));
print("Всего документов в grades: " + db.grades.countDocuments());
