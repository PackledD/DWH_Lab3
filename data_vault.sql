-- 1. Хаб: Факультеты
CREATE TABLE hub_faculty (
    hk_faculty      BYTEA PRIMARY KEY,
    faculty_code    VARCHAR(10) NOT NULL UNIQUE,
    load_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source   VARCHAR(50) NOT NULL
);

-- 2. Хаб: Кафедры
CREATE TABLE hub_department (
    hk_department   BYTEA PRIMARY KEY,
    department_code VARCHAR(10) NOT NULL UNIQUE,
    load_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source   VARCHAR(50) NOT NULL
);

-- 3. Хаб: Преподаватели
CREATE TABLE hub_teacher (
    hk_teacher      BYTEA PRIMARY KEY,
    teacher_code    VARCHAR(20) NOT NULL UNIQUE,
    load_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source   VARCHAR(50) NOT NULL
);

-- 4. Хаб: Дисциплины
CREATE TABLE hub_discipline (
    hk_discipline   BYTEA PRIMARY KEY,
    discipline_code VARCHAR(20) NOT NULL UNIQUE,
    load_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source   VARCHAR(50) NOT NULL
);

-- 5. Хаб: Группы студентов
CREATE TABLE hub_student_group (
    hk_student_group BYTEA PRIMARY KEY,
    group_number    VARCHAR(10) NOT NULL,
    faculty_code    VARCHAR(10) NOT NULL,
    load_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source   VARCHAR(50) NOT NULL,
    CONSTRAINT uk_hub_group UNIQUE (group_number, faculty_code)
);

-- 6. Хаб: Студенты
CREATE TABLE hub_student (
    hk_student      BYTEA PRIMARY KEY,
    student_card    VARCHAR(20) NOT NULL UNIQUE,
    load_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source   VARCHAR(50) NOT NULL
);

-- 7. Хаб: Аудитории
CREATE TABLE hub_classroom (
    hk_classroom    BYTEA PRIMARY KEY,
    building_number VARCHAR(10) NOT NULL,
    room_number     VARCHAR(10) NOT NULL,
    load_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source   VARCHAR(50) NOT NULL,
    CONSTRAINT uk_hub_classroom UNIQUE (building_number, room_number)
);

-- 1. Линк: Факультет - Кафедра
CREATE TABLE link_faculty_department (
    hk_link_fac_dep BYTEA PRIMARY KEY,
    hk_faculty      BYTEA NOT NULL REFERENCES hub_faculty(hk_faculty) ON DELETE CASCADE,
    hk_department   BYTEA NOT NULL REFERENCES hub_department(hk_department) ON DELETE CASCADE,
    load_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source   VARCHAR(50) NOT NULL,
    CONSTRAINT uk_link_fac_dep UNIQUE (hk_faculty, hk_department)
);

-- 2. Линк: Кафедра - Преподаватель
CREATE TABLE link_department_teacher (
    hk_link_dep_teacher BYTEA PRIMARY KEY,
    hk_department       BYTEA NOT NULL REFERENCES hub_department(hk_department),
    hk_teacher          BYTEA NOT NULL REFERENCES hub_teacher(hk_teacher),
    load_date           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source       VARCHAR(50) NOT NULL,
    CONSTRAINT uk_link_dep_teacher UNIQUE (hk_department, hk_teacher)
);

-- 3. Линк: Группа - Учебный план
CREATE TABLE link_group_study_plan (
    hk_link_group_plan BYTEA PRIMARY KEY,
    hk_student_group   BYTEA NOT NULL REFERENCES hub_student_group(hk_student_group),
    hk_discipline      BYTEA NOT NULL REFERENCES hub_discipline(hk_discipline),
    load_date          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source      VARCHAR(50) NOT NULL,
    CONSTRAINT uk_link_group_plan UNIQUE (hk_student_group, hk_discipline)
);

-- 4. Линк: Учебный план - Дисциплина
CREATE TABLE link_study_plan_discipline (
    hk_link_plan_disc BYTEA PRIMARY KEY,
    hk_student_group  BYTEA NOT NULL REFERENCES hub_student_group(hk_student_group),
    hk_discipline     BYTEA NOT NULL REFERENCES hub_discipline(hk_discipline),
    load_date         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source     VARCHAR(50) NOT NULL
);

-- 5. Линк: Преподаватель - учебный план (учебная нагрузка)
CREATE TABLE link_teaching_load (
    hk_link_load        BYTEA PRIMARY KEY,
    hk_teacher          BYTEA NOT NULL REFERENCES hub_teacher(hk_teacher),
    hk_student_group    BYTEA NOT NULL REFERENCES hub_student_group(hk_student_group),
    hk_discipline       BYTEA NOT NULL REFERENCES hub_discipline(hk_discipline),
    load_date           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source       VARCHAR(50) NOT NULL,
    CONSTRAINT uk_link_load UNIQUE (hk_teacher, hk_student_group, hk_discipline)
);

-- 6. Линк: Нагрузка - аудитория - временной слот (расписание)
CREATE TABLE link_schedule (
    hk_link_schedule    BYTEA PRIMARY KEY,
    hk_link_load        BYTEA NOT NULL REFERENCES link_teaching_load(hk_link_load),
    hk_classroom        BYTEA NOT NULL REFERENCES hub_classroom(hk_classroom),
    load_date           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source       VARCHAR(50) NOT NULL,
    CONSTRAINT uk_link_schedule UNIQUE (hk_link_load, hk_classroom)
);

-- 7. Линк: Студент - Группа
CREATE TABLE link_student_group (
    hk_link_student_group  BYTEA PRIMARY KEY,
    hk_student             BYTEA NOT NULL REFERENCES hub_student(hk_student),
    hk_student_group       BYTEA NOT NULL REFERENCES hub_student_group(hk_student_group),
    load_date              TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    record_source          VARCHAR(50) NOT NULL,
    CONSTRAINT uk_link_student_group UNIQUE (hk_student, hk_student_group)
);

-- 1. Сателлит факультета (неисторичный)
CREATE TABLE sat_faculty_details (
    hk_faculty      BYTEA NOT NULL REFERENCES hub_faculty(hk_faculty) ON DELETE CASCADE,
    load_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    faculty_name    VARCHAR(200) NOT NULL,
    dean_name       VARCHAR(100),
    hash_diff       BYTEA NOT NULL,
    record_source   VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_faculty)
);


-- 2. Сателлит кафедры (неисторичный)
CREATE TABLE sat_department_details (
    hk_department   BYTEA NOT NULL REFERENCES hub_department(hk_department) ON DELETE CASCADE,
    load_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    department_name VARCHAR(200) NOT NULL,
    head_name       VARCHAR(100),
    hash_diff       BYTEA NOT NULL,
    record_source   VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_department)
);

-- 3. Сателлит аудитории (неисторичный)
CREATE TABLE sat_classroom_details (
    hk_classroom    BYTEA NOT NULL REFERENCES hub_classroom(hk_classroom) ON DELETE CASCADE,
    load_date       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    capacity        INTEGER NOT NULL,
    has_computers   BOOLEAN DEFAULT FALSE,
    classroom_type  VARCHAR(30),
    hash_diff       BYTEA NOT NULL,
    record_source   VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_classroom)
);

-- 4. Сателлит преподавателя
CREATE TABLE sat_teacher_details (
    hk_teacher      BYTEA NOT NULL REFERENCES hub_teacher(hk_teacher) ON DELETE CASCADE,
    load_date       TIMESTAMP NOT NULL,
    end_date        TIMESTAMP,
    last_name       VARCHAR(50) NOT NULL,
    first_name      VARCHAR(50) NOT NULL,
    middle_name     VARCHAR(50),
    academic_degree VARCHAR(100),
    academic_title  VARCHAR(100),
    hire_date       DATE,
    email           VARCHAR(100),
    hash_diff       BYTEA NOT NULL,
    record_source   VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_teacher, load_date)
);

-- 5. Сателлит дисциплины
CREATE TABLE sat_discipline_details (
    hk_discipline   BYTEA NOT NULL REFERENCES hub_discipline(hk_discipline) ON DELETE CASCADE,
    load_date       TIMESTAMP NOT NULL,
    end_date        TIMESTAMP,
    discipline_name VARCHAR(200) NOT NULL,
    short_name      VARCHAR(50),
    total_hours     INTEGER,
    lecture_hours   INTEGER,
    practice_hours  INTEGER,
    lab_hours       INTEGER,
    control_type    VARCHAR(20),
    hash_diff       BYTEA NOT NULL,
    record_source   VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_discipline, load_date)
);

-- 6. Сателлит группы
CREATE TABLE sat_group_details (
    hk_student_group BYTEA NOT NULL REFERENCES hub_student_group(hk_student_group) ON DELETE CASCADE,
    load_date        TIMESTAMP NOT NULL,
    end_date         TIMESTAMP,
    course_number    INTEGER NOT NULL,
    speciality_code  VARCHAR(20),
    speciality_name  VARCHAR(200),
    enrollment_year  INTEGER,
    hash_diff        BYTEA NOT NULL,
    record_source    VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_student_group, load_date)
);

-- 7. Сателлит студента
CREATE TABLE sat_student_details (
    hk_student      BYTEA NOT NULL REFERENCES hub_student(hk_student) ON DELETE CASCADE,
    load_date       TIMESTAMP NOT NULL,
    end_date        TIMESTAMP,
    last_name       VARCHAR(50) NOT NULL,
    first_name      VARCHAR(50) NOT NULL,
    middle_name     VARCHAR(50),
    birth_date      DATE,
    status          VARCHAR(20),
    current_group   VARCHAR(10),
    hash_diff       BYTEA NOT NULL,
    record_source   VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_student, load_date)
);

-- 8. Сателлит для связи студент - группа
CREATE TABLE sat_student_group_period (
    hk_link_student_group  BYTEA NOT NULL REFERENCES link_student_group(hk_link_student_group) ON DELETE CASCADE,
    load_date              TIMESTAMP NOT NULL,
    end_date               TIMESTAMP,
    start_date             DATE NOT NULL,
    end_date_period        DATE,
    is_active              BOOLEAN DEFAULT TRUE,
    hash_diff              BYTEA NOT NULL,
    record_source          VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_link_student_group, load_date)
);

-- 9. Сателлит учебного плана
CREATE TABLE sat_study_plan_details (
    hk_link_plan_disc   BYTEA NOT NULL REFERENCES link_study_plan_discipline(hk_link_plan_disc) ON DELETE CASCADE,
    load_date           TIMESTAMP NOT NULL,
    end_date            TIMESTAMP,
    semester_number     INTEGER NOT NULL,
    course_number       INTEGER NOT NULL,
    lecture_hours_plan  INTEGER,
    practice_hours_plan INTEGER,
    lab_hours_plan      INTEGER,
    is_optional         BOOLEAN,
    hash_diff           BYTEA NOT NULL,
    record_source       VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_link_plan_disc, load_date)
);

-- 10. Сателлит нагрузки
CREATE TABLE sat_teaching_load_details (
    hk_link_load            BYTEA NOT NULL REFERENCES link_teaching_load(hk_link_load) ON DELETE CASCADE,
    load_date               TIMESTAMP NOT NULL,
    end_date                TIMESTAMP,
    academic_year           VARCHAR(9) NOT NULL,
    assigned_lecture_hours  INTEGER,
    assigned_practice_hours INTEGER,
    assigned_lab_hours      INTEGER,
    hash_diff               BYTEA NOT NULL,
    record_source           VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_link_load, load_date)
);

-- 11. Сателлит расписания
CREATE TABLE sat_schedule_details (
    hk_link_schedule    BYTEA NOT NULL REFERENCES link_schedule(hk_link_schedule) ON DELETE CASCADE,
    load_date           TIMESTAMP NOT NULL,
    end_date            TIMESTAMP,
    week_day            INTEGER NOT NULL,
    week_type           VARCHAR(10),
    lesson_date         DATE NOT NULL,
    lesson_type         VARCHAR(20),
    time_slot_start     TIME,
    time_slot_end       TIME,
    hash_diff           BYTEA NOT NULL,
    record_source       VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_link_schedule, load_date)
);

-- 1. Представление: Текущее расписание
CREATE VIEW v_current_schedule AS
SELECT 
    t.last_name || ' ' || t.first_name AS teacher_name,
    d.discipline_name,
    hg.group_number,
    hc.building_number || ', ауд. ' || hc.room_number AS classroom,
    s.lesson_date,
    s.lesson_type,
    s.week_day
FROM link_schedule ls
JOIN sat_schedule_details s ON s.hk_link_schedule = ls.hk_link_schedule AND s.end_date IS NULL
JOIN link_teaching_load ltl ON ltl.hk_link_load = ls.hk_link_load
JOIN hub_teacher ht ON ht.hk_teacher = ltl.hk_teacher
JOIN sat_teacher_details t ON t.hk_teacher = ht.hk_teacher AND t.end_date IS NULL
JOIN hub_discipline hd ON hd.hk_discipline = ltl.hk_discipline
JOIN sat_discipline_details d ON d.hk_discipline = hd.hk_discipline AND d.end_date IS NULL
JOIN hub_student_group hg ON hg.hk_student_group = ltl.hk_student_group
JOIN sat_group_details g ON g.hk_student_group = hg.hk_student_group AND g.end_date IS NULL
JOIN hub_classroom hc ON hc.hk_classroom = ls.hk_classroom
JOIN sat_classroom_details c ON c.hk_classroom = hc.hk_classroom;
