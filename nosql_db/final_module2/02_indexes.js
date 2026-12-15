// 02_indexes.js - вторичные индексы
// каждый индекс построен под конкретный типовой запрос (номер запроса - в комментарии)

db = db.getSiblingDB("university");

// students
db.students.createIndex({ record_book: 1 }, { unique: true, name: "ux_record_book" });          // поиск по зачетке, запрет дублей
db.students.createIndex({ email: 1 }, { unique: true, name: "ux_student_email" });              // вход в систему по почте
db.students.createIndex({ group: 1, "full_name.last": 1 }, { name: "ix_group_name" });          // список группы по алфавиту

// teachers
db.teachers.createIndex({ email: 1 }, { unique: true, name: "ux_teacher_email" });

// courses
db.courses.createIndex({ code: 1 }, { unique: true, name: "ux_course_code" });

// grades
// запрещает выставить одну и ту же оценку дважды - по префиксу (student._id, academic_year, module)
// обслуживает запросы студента о своих оценках (запросы 1-3)
db.grades.createIndex(
  { "student._id": 1, academic_year: 1, module: 1, "course._id": 1, control_type: 1, attempt: 1 },
  { unique: true, name: "ux_grade" }
);
// ведомость группы по дисциплине и статистика группы (запросы 6, 7)
db.grades.createIndex(
  { "course._id": 1, "student.group": 1, academic_year: 1, module: 1 },
  { name: "ix_course_group_period" }
);
// отчеты деканата по факультету за модуль: должники, отличники, рейтинг (запросы 8-11)
db.grades.createIndex(
  { "student.faculty": 1, academic_year: 1, control_type: 1, module: 1 },
  { name: "ix_faculty_period_type" }
);
// оценки, выставленные преподавателем (запрос 12)
db.grades.createIndex(
  { "teacher._id": 1, graded_at: -1 },
  { name: "ix_teacher_date" }
);

["students", "teachers", "courses", "grades"].forEach(c => {
  print(c + ": " + db[c].getIndexes().map(i => i.name).join(", "));
});
