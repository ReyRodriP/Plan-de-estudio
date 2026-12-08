-- Esquema inicial para el seguimiento academico.
-- Validar con fuentes vigentes de la UASD antes de cargar datos reales:
-- escala de calificaciones, formula del indice, estados y reglas de prerrequisitos.
--
-- Un plan publicado debe tratarse como inmutable. Los cambios curriculares se
-- registran creando otra version del plan, para preservar el historial estudiantil.
-- En prerrequisite_groups, todas las agrupaciones de un curso son obligatorias
-- (AND); dentro de cada agrupacion basta cumplir una opcion (OR).

CREATE TABLE grade_scales (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    source_description TEXT,
    source_url TEXT,
    verified_at DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE grade_scale_entries (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    grade_scale_id BIGINT NOT NULL
        REFERENCES grade_scales(id) ON DELETE CASCADE,
    grade_label VARCHAR(20) NOT NULL,
    minimum_score NUMERIC(6, 2) NOT NULL,
    maximum_score NUMERIC(6, 2) NOT NULL,
    quality_points NUMERIC(6, 3) NOT NULL,
    CONSTRAINT grade_scale_entry_score_range
        CHECK (minimum_score <= maximum_score),
    CONSTRAINT grade_scale_entry_unique_label
        UNIQUE (grade_scale_id, grade_label),
    CONSTRAINT grade_scale_entry_unique_range
        UNIQUE (grade_scale_id, minimum_score, maximum_score)
);

CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(160) NOT NULL,
    email VARCHAR(254) NOT NULL,
    password_hash TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'student',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT users_role_allowed CHECK (role IN ('student', 'admin'))
);

CREATE UNIQUE INDEX users_email_lower_unique ON users (LOWER(email));

CREATE TABLE students (
    user_id BIGINT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    student_number VARCHAR(30) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE careers (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,
    name VARCHAR(200) NOT NULL,
    institution VARCHAR(200) NOT NULL DEFAULT 'Universidad Autonoma de Santo Domingo',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE curriculum_versions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    career_id BIGINT NOT NULL REFERENCES careers(id) ON DELETE RESTRICT,
    grading_scale_id BIGINT REFERENCES grade_scales(id) ON DELETE RESTRICT,
    version_code VARCHAR(40) NOT NULL,
    name VARCHAR(200) NOT NULL,
    effective_from DATE,
    effective_to DATE,
    source_description TEXT,
    source_url TEXT,
    verified_at DATE,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT curriculum_version_dates_valid
        CHECK (effective_to IS NULL OR effective_from IS NULL OR effective_to >= effective_from),
    CONSTRAINT curriculum_version_code_unique
        UNIQUE (career_id, version_code),
    CONSTRAINT curriculum_version_id_career_unique
        UNIQUE (id, career_id)
);

CREATE TABLE curriculum_courses (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    curriculum_version_id BIGINT NOT NULL
        REFERENCES curriculum_versions(id) ON DELETE RESTRICT,
    code VARCHAR(30) NOT NULL,
    name VARCHAR(200) NOT NULL,
    suggested_semester SMALLINT,
    credits NUMERIC(5, 2) NOT NULL,
    theoretical_hours NUMERIC(5, 2) NOT NULL DEFAULT 0,
    practical_hours NUMERIC(5, 2) NOT NULL DEFAULT 0,
    course_type VARCHAR(20) NOT NULL DEFAULT 'required',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT curriculum_course_semester_positive
        CHECK (suggested_semester IS NULL OR suggested_semester > 0),
    CONSTRAINT curriculum_course_credits_nonnegative CHECK (credits >= 0),
    CONSTRAINT curriculum_course_hours_nonnegative
        CHECK (theoretical_hours >= 0 AND practical_hours >= 0),
    CONSTRAINT curriculum_course_type_allowed
        CHECK (course_type IN ('required', 'elective', 'optional', 'thesis', 'other')),
    CONSTRAINT curriculum_course_code_unique
        UNIQUE (curriculum_version_id, code),
    CONSTRAINT curriculum_course_id_version_unique
        UNIQUE (id, curriculum_version_id)
);

CREATE TABLE prerequisite_groups (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    curriculum_version_id BIGINT NOT NULL,
    target_course_id BIGINT NOT NULL,
    description VARCHAR(200),
    CONSTRAINT prerequisite_group_target_same_plan
        FOREIGN KEY (target_course_id, curriculum_version_id)
        REFERENCES curriculum_courses(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT prerequisite_group_id_version_unique
        UNIQUE (id, curriculum_version_id)
);

CREATE TABLE prerequisite_options (
    prerequisite_group_id BIGINT NOT NULL,
    curriculum_version_id BIGINT NOT NULL,
    prerequisite_course_id BIGINT NOT NULL,
    PRIMARY KEY (prerequisite_group_id, prerequisite_course_id),
    CONSTRAINT prerequisite_option_group_same_plan
        FOREIGN KEY (prerequisite_group_id, curriculum_version_id)
        REFERENCES prerequisite_groups(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT prerequisite_option_course_same_plan
        FOREIGN KEY (prerequisite_course_id, curriculum_version_id)
        REFERENCES curriculum_courses(id, curriculum_version_id) ON DELETE RESTRICT
);

CREATE TABLE academic_terms (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    academic_year SMALLINT NOT NULL,
    term_code VARCHAR(30) NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    starts_on DATE,
    ends_on DATE,
    CONSTRAINT academic_term_dates_valid
        CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on),
    CONSTRAINT academic_term_year_code_unique UNIQUE (academic_year, term_code)
);

CREATE TABLE student_curricula (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_user_id BIGINT NOT NULL REFERENCES students(user_id) ON DELETE RESTRICT,
    career_id BIGINT NOT NULL,
    curriculum_version_id BIGINT NOT NULL,
    started_on DATE NOT NULL DEFAULT CURRENT_DATE,
    ended_on DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT student_curriculum_dates_valid
        CHECK (ended_on IS NULL OR ended_on >= started_on),
    CONSTRAINT student_curriculum_version_matches_career
        FOREIGN KEY (curriculum_version_id, career_id)
        REFERENCES curriculum_versions(id, career_id) ON DELETE RESTRICT,
    CONSTRAINT student_curriculum_id_version_unique
        UNIQUE (id, curriculum_version_id)
);

CREATE UNIQUE INDEX student_one_active_curriculum
    ON student_curricula (student_user_id, career_id)
    WHERE ended_on IS NULL;

CREATE TABLE student_course_attempts (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_curriculum_id BIGINT NOT NULL,
    curriculum_version_id BIGINT NOT NULL,
    curriculum_course_id BIGINT NOT NULL,
    academic_term_id BIGINT REFERENCES academic_terms(id) ON DELETE RESTRICT,
    attempt_number SMALLINT NOT NULL,
    status VARCHAR(20) NOT NULL,
    numeric_grade NUMERIC(6, 2),
    grade_label VARCHAR(20),
    started_on DATE,
    completed_on DATE,
    source VARCHAR(20) NOT NULL DEFAULT 'manual',
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT student_attempt_positive_number CHECK (attempt_number > 0),
    CONSTRAINT student_attempt_status_allowed
        CHECK (status IN ('in_progress', 'passed', 'failed', 'withdrawn', 'incomplete', 'transferred')),
    CONSTRAINT student_attempt_source_allowed CHECK (source IN ('manual', 'imported', 'admin')),
    CONSTRAINT student_attempt_dates_valid
        CHECK (completed_on IS NULL OR started_on IS NULL OR completed_on >= started_on),
    CONSTRAINT student_attempt_student_curriculum_same_version
        FOREIGN KEY (student_curriculum_id, curriculum_version_id)
        REFERENCES student_curricula(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT student_attempt_course_same_version
        FOREIGN KEY (curriculum_course_id, curriculum_version_id)
        REFERENCES curriculum_courses(id, curriculum_version_id) ON DELETE RESTRICT,
    CONSTRAINT student_attempt_number_unique
        UNIQUE (student_curriculum_id, curriculum_course_id, attempt_number)
);

CREATE TABLE study_plans (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_curriculum_id BIGINT NOT NULL,
    curriculum_version_id BIGINT NOT NULL,
    academic_term_id BIGINT NOT NULL REFERENCES academic_terms(id) ON DELETE RESTRICT,
    name VARCHAR(120) NOT NULL DEFAULT 'Plan de estudios',
    status VARCHAR(20) NOT NULL DEFAULT 'draft',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT study_plan_status_allowed
        CHECK (status IN ('draft', 'finalized', 'archived')),
    CONSTRAINT study_plan_student_curriculum_same_version
        FOREIGN KEY (student_curriculum_id, curriculum_version_id)
        REFERENCES student_curricula(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT study_plan_id_version_unique UNIQUE (id, curriculum_version_id)
);

CREATE UNIQUE INDEX study_plan_one_draft_per_term
    ON study_plans (student_curriculum_id, academic_term_id)
    WHERE status = 'draft';

CREATE TABLE study_plan_courses (
    study_plan_id BIGINT NOT NULL,
    curriculum_version_id BIGINT NOT NULL,
    curriculum_course_id BIGINT NOT NULL,
    position SMALLINT,
    added_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (study_plan_id, curriculum_course_id),
    CONSTRAINT study_plan_course_plan_same_version
        FOREIGN KEY (study_plan_id, curriculum_version_id)
        REFERENCES study_plans(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT study_plan_course_course_same_version
        FOREIGN KEY (curriculum_course_id, curriculum_version_id)
        REFERENCES curriculum_courses(id, curriculum_version_id) ON DELETE RESTRICT,
    CONSTRAINT study_plan_course_position_positive CHECK (position IS NULL OR position > 0)
);

CREATE INDEX curriculum_courses_version_semester_idx
    ON curriculum_courses (curriculum_version_id, suggested_semester);
CREATE INDEX prerequisite_groups_target_idx
    ON prerequisite_groups (target_course_id);
CREATE INDEX prerequisite_options_course_idx
    ON prerequisite_options (prerequisite_course_id);
CREATE INDEX student_curricula_student_idx
    ON student_curricula (student_user_id);
CREATE INDEX student_attempts_curriculum_course_idx
    ON student_course_attempts (student_curriculum_id, curriculum_course_id);
CREATE INDEX student_attempts_term_idx
    ON student_course_attempts (academic_term_id);
CREATE INDEX study_plans_term_idx
    ON study_plans (academic_term_id);
