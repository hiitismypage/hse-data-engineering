// 01_schema.js - создание базы university и коллекций со схемами ($jsonSchema)
// mongosh 01_schema.js

db = db.getSiblingDB("university");
db.dropDatabase();

// Студенты
db.createCollection("students", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["record_book", "full_name", "email", "faculty", "program", "group", "admission_year", "status"],
      properties: {
        record_book: { bsonType: "string", pattern: "^[0-9]{2}[А-Я]{2,3}[0-9]{3}$", description: "номер зачетной книжки" },
        full_name: {
          bsonType: "object",
          required: ["last", "first"],
          properties: {
            last:   { bsonType: "string", minLength: 1 },
            first:  { bsonType: "string", minLength: 1 },
            middle: { bsonType: "string" }
          }
        },
        email:   { bsonType: "string", pattern: "^[^@]+@edu\\.hse\\.ru$" },
        faculty: { bsonType: "string" },
        program: {
          bsonType: "object",
          required: ["code", "title", "level"],
          properties: {
            code:  { bsonType: "string" },
            title: { bsonType: "string" },
            level: { enum: ["бакалавриат", "магистратура", "аспирантура"] }
          }
        },
        group:          { bsonType: "string" },
        admission_year: { bsonType: "int", minimum: 2000, maximum: 2100 },
        status:         { enum: ["учится", "академический отпуск", "отчислен", "выпускник"] }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

// Преподаватели
db.createCollection("teachers", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["full_name", "email", "department", "position"],
      properties: {
        full_name: {
          bsonType: "object",
          required: ["last", "first"],
          properties: {
            last:   { bsonType: "string", minLength: 1 },
            first:  { bsonType: "string", minLength: 1 },
            middle: { bsonType: "string" }
          }
        },
        email:      { bsonType: "string", pattern: "^[^@]+@hse\\.ru$" },
        department: { bsonType: "string" },
        position:   { enum: ["ассистент", "преподаватель", "старший преподаватель", "доцент", "профессор"] }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

// Дисциплины
db.createCollection("courses", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["code", "title", "credits", "control_form", "programs"],
      properties: {
        code:         { bsonType: "string", pattern: "^[A-Z]{2,6}$" },
        title:        { bsonType: "string", minLength: 1 },
        credits:      { bsonType: "int", minimum: 1, maximum: 30 },
        control_form: { enum: ["экзамен", "зачет"] },
        programs:     { bsonType: "array", minItems: 1, items: { bsonType: "string" } },
        weights: {
          bsonType: "object",
          description: "веса элементов контроля в формуле итоговой оценки"
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

// Оценки: один документ - одна оценка
db.createCollection("grades", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["student", "course", "teacher", "academic_year", "module", "control_type", "attempt", "score", "graded_at"],
      properties: {
        student: {
          bsonType: "object",
          required: ["_id", "record_book", "name", "group", "faculty"],
          properties: {
            _id:         { bsonType: "objectId" },
            record_book: { bsonType: "string" },
            name:        { bsonType: "string" },
            group:       { bsonType: "string" },
            faculty:     { bsonType: "string" }
          }
        },
        course: {
          bsonType: "object",
          required: ["_id", "code", "title"],
          properties: {
            _id:   { bsonType: "objectId" },
            code:  { bsonType: "string" },
            title: { bsonType: "string" }
          }
        },
        teacher: {
          bsonType: "object",
          required: ["_id", "name"],
          properties: {
            _id:  { bsonType: "objectId" },
            name: { bsonType: "string" }
          }
        },
        academic_year: { bsonType: "string", pattern: "^[0-9]{4}/[0-9]{4}$" },
        module:        { bsonType: "int", minimum: 1, maximum: 4 },
        control_type:  { enum: ["домашнее задание", "контрольная работа", "тест", "экзамен", "итоговая"] },
        attempt:       { bsonType: "int", minimum: 1, maximum: 3, description: "1 - основная сдача, 2-3 - пересдачи" },
        score:         { bsonType: "int", minimum: 0, maximum: 10, description: "оценка по 10-балльной шкале" },
        graded_at:     { bsonType: "date" },
        comment:       { bsonType: "string" },
        history: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["old_score", "changed_at", "reason"],
            properties: {
              old_score:  { bsonType: "int", minimum: 0, maximum: 10 },
              changed_at: { bsonType: "date" },
              reason:     { bsonType: "string", minLength: 1 }
            }
          }
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

print("Коллекции созданы: " + db.getCollectionNames().sort().join(", "));
