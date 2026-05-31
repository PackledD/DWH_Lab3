-- 1. Справочник факультетов
CREATE TABLE faculty (
    faculty_id      SERIAL PRIMARY KEY,
    faculty_name    VARCHAR(200) NOT NULL,
    dean_name       VARCHAR(100),
    created_date    DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 2. Кафедры
CREATE TABLE department (
    department_id   SERIAL PRIMARY KEY,
    faculty_id      INTEGER NOT NULL REFERENCES faculty(faculty_id) ON DELETE RESTRICT,
    department_name VARCHAR(200) NOT NULL,
    head_name       VARCHAR(100),
    created_date    DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 3. Преподаватели
CREATE TABLE teacher (
    teacher_id      SERIAL PRIMARY KEY,
    department_id   INTEGER NOT NULL REFERENCES department(department_id) ON DELETE RESTRICT,
    last_name       VARCHAR(50) NOT NULL,
    first_name      VARCHAR(50) NOT NULL,
    middle_name     VARCHAR(50),
    academic_degree VARCHAR(100),
    academic_title  VARCHAR(100),
    hire_date       DATE NOT NULL,
    email           VARCHAR(100)
);

-- 4. Дисциплины
CREATE TABLE discipline (
    discipline_id       SERIAL PRIMARY KEY,
    department_id       INTEGER NOT NULL REFERENCES department(department_id) ON DELETE RESTRICT,
    discipline_name     VARCHAR(200) NOT NULL,
    short_name          VARCHAR(50),
    total_hours         INTEGER NOT NULL CHECK (total_hours > 0),
    lecture_hours       INTEGER DEFAULT 0 CHECK (lecture_hours >= 0),
    practice_hours      INTEGER DEFAULT 0 CHECK (practice_hours >= 0),
    lab_hours           INTEGER DEFAULT 0 CHECK (lab_hours >= 0),
    self_study_hours    INTEGER DEFAULT 0 CHECK (self_study_hours >= 0),
    credit_units        INTEGER DEFAULT 0,
    control_type        VARCHAR(20) CHECK (control_type IN ('Экзамен', 'Зачёт', 'Курсовая', 'Дифф. зачёт'))
);

-- 5. Группы студентов
CREATE TABLE student_group (
    group_id        SERIAL PRIMARY KEY,
    faculty_id      INTEGER NOT NULL REFERENCES faculty(faculty_id) ON DELETE RESTRICT,
    group_number    VARCHAR(10) NOT NULL,
    course_number   INTEGER NOT NULL CHECK (course_number BETWEEN 1 AND 6),
    speciality_code VARCHAR(20),
    speciality_name VARCHAR(200),
    enrollment_year INTEGER NOT NULL,
    CONSTRAINT uk_group_number_faculty UNIQUE (group_number, faculty_id)
);

-- 6. Студенты
CREATE TABLE student (
    student_id      SERIAL PRIMARY KEY,
    group_id        INTEGER NOT NULL REFERENCES student_group(group_id) ON DELETE RESTRICT,
    student_number  VARCHAR(20) NOT NULL UNIQUE,
    last_name       VARCHAR(50) NOT NULL,
    first_name      VARCHAR(50) NOT NULL,
    middle_name     VARCHAR(50),
    birth_date      DATE,
    enrollment_date DATE NOT NULL,
    status          VARCHAR(20) DEFAULT 'Обучается' CHECK (status IN ('Обучается', 'Академический отпуск', 'Отчислен', 'Выпускник'))
);

-- 7. Учебный план
CREATE TABLE study_plan (
    study_plan_id   SERIAL PRIMARY KEY,
    group_id        INTEGER NOT NULL REFERENCES student_group(group_id) ON DELETE CASCADE,
    discipline_id   INTEGER NOT NULL REFERENCES discipline(discipline_id) ON DELETE RESTRICT,
    semester_number INTEGER NOT NULL CHECK (semester_number BETWEEN 1 AND 12),
    course_number   INTEGER NOT NULL CHECK (course_number BETWEEN 1 AND 6),
    lecture_hours_plan   INTEGER DEFAULT 0,
    practice_hours_plan  INTEGER DEFAULT 0,
    lab_hours_plan       INTEGER DEFAULT 0,
    is_optional     BOOLEAN DEFAULT FALSE,
    CONSTRAINT uk_plan_group_discipline_semester UNIQUE (group_id, discipline_id, semester_number)
);

-- 8. Распределение учебной нагрузки (преподаватель - дисциплина - группа - семестр)
CREATE TABLE teaching_load (
    teaching_load_id SERIAL PRIMARY KEY,
    teacher_id       INTEGER NOT NULL REFERENCES teacher(teacher_id) ON DELETE RESTRICT,
    study_plan_id    INTEGER NOT NULL REFERENCES study_plan(study_plan_id) ON DELETE CASCADE,
    assigned_lecture_hours  INTEGER DEFAULT 0 CHECK (assigned_lecture_hours >= 0),
    assigned_practice_hours INTEGER DEFAULT 0 CHECK (assigned_practice_hours >= 0),
    assigned_lab_hours      INTEGER DEFAULT 0 CHECK (assigned_lab_hours >= 0),
    academic_year    VARCHAR(9) NOT NULL,              -- '2024-2025'
    CONSTRAINT uk_load_teacher_plan_year UNIQUE (teacher_id, study_plan_id, academic_year)
);

-- 9. Аудитории
CREATE TABLE classroom (
    classroom_id    SERIAL PRIMARY KEY,
    building_number VARCHAR(10) NOT NULL,
    room_number     VARCHAR(10) NOT NULL,
    capacity        INTEGER NOT NULL CHECK (capacity > 0),
    has_computers   BOOLEAN DEFAULT FALSE,
    classroom_type  VARCHAR(30) CHECK (classroom_type IN ('Лекционная', 'Практическая', 'Лабораторная', 'Компьютерная')),
    CONSTRAINT uk_classroom_building_room UNIQUE (building_number, room_number)
);

-- 10. Время пар
CREATE TABLE time_slot (
    time_slot_id    SERIAL PRIMARY KEY,
    slot_number     INTEGER NOT NULL UNIQUE,
    start_time      TIME NOT NULL,
    end_time        TIME NOT NULL
);

-- 11. Расписание занятий
CREATE TABLE schedule (
    schedule_id      SERIAL PRIMARY KEY,
    teaching_load_id INTEGER NOT NULL REFERENCES teaching_load(teaching_load_id) ON DELETE CASCADE,
    classroom_id     INTEGER NOT NULL REFERENCES classroom(classroom_id) ON DELETE RESTRICT,
    time_slot_id     INTEGER NOT NULL REFERENCES time_slot(time_slot_id) ON DELETE RESTRICT,
    week_day         INTEGER NOT NULL CHECK (week_day BETWEEN 1 AND 7),
    week_type        VARCHAR(10) DEFAULT 'Обе' CHECK (week_type IN ('Числитель', 'Знаменатель', 'Обе')),
    lesson_date      DATE NOT NULL,
    lesson_type      VARCHAR(20) CHECK (lesson_type IN ('Лекция', 'Практика', 'Лабораторная')),
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_schedule_unique UNIQUE (teaching_load_id, lesson_date, time_slot_id)
);
