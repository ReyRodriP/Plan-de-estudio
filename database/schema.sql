-- Esquema inicial para el seguimiento academico de planes UASD.
-- Reglas del plan 200820 tomadas del pensum oficial facilitado por el proyecto.
-- Confirmar reglas academicas especiales antes de cargar datos y publicar.
--
-- Un plan publicado se conserva sin cambios; una actualizacion curricular crea
-- otra curriculum_version. Los estudiantes mantienen su version hasta que se
-- registre una transicion explicita.
--
-- En course_requirement_groups, cada grupo es obligatorio (AND). Dentro de
-- cada grupo basta cumplir una opcion (OR); cada opcion indica si es prerequisito
-- o correquisito.
--
-- Los intentos se asocian a un periodo academico. Los intentos pasados,
-- reprobados y retirados conservan su fecha de cierre; retirado representa
-- tambien una asignatura cancelada por el estudiante.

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
    version_code VARCHAR(40) NOT NULL,
    name VARCHAR(200) NOT NULL,
    effective_from DATE,
    effective_to DATE,
    source_description TEXT,
    source_url TEXT,
    verified_at DATE,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,
    is_current BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT curriculum_version_dates_valid
        CHECK (effective_to IS NULL OR effective_from IS NULL OR effective_to >= effective_from),
    CONSTRAINT curriculum_current_version_published
        CHECK (NOT is_current OR is_published),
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

CREATE UNIQUE INDEX curriculum_one_current_version_per_career
    ON curriculum_versions (career_id)
    WHERE is_current = TRUE;

CREATE TABLE course_requirement_groups (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    curriculum_version_id BIGINT NOT NULL,
    target_course_id BIGINT NOT NULL,
    description VARCHAR(200),
    CONSTRAINT course_requirement_group_target_same_plan
        FOREIGN KEY (target_course_id, curriculum_version_id)
        REFERENCES curriculum_courses(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT course_requirement_group_id_version_unique
        UNIQUE (id, curriculum_version_id)
);

CREATE TABLE course_requirement_options (
    requirement_group_id BIGINT NOT NULL,
    curriculum_version_id BIGINT NOT NULL,
    required_course_id BIGINT NOT NULL,
    relation_type VARCHAR(20) NOT NULL,
    PRIMARY KEY (requirement_group_id, required_course_id, relation_type),
    CONSTRAINT course_requirement_option_relation_allowed
        CHECK (relation_type IN ('prerequisite', 'corequisite')),
    CONSTRAINT course_requirement_option_group_same_plan
        FOREIGN KEY (requirement_group_id, curriculum_version_id)
        REFERENCES course_requirement_groups(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT course_requirement_option_course_same_plan
        FOREIGN KEY (required_course_id, curriculum_version_id)
        REFERENCES curriculum_courses(id, curriculum_version_id) ON DELETE RESTRICT
);

CREATE TABLE curriculum_course_equivalencies (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    curriculum_version_id BIGINT NOT NULL,
    target_course_id BIGINT NOT NULL,
    equivalent_code VARCHAR(30) NOT NULL,
    equivalent_name VARCHAR(200),
    equivalent_course_id BIGINT REFERENCES curriculum_courses(id) ON DELETE RESTRICT,
    source_description TEXT,
    source_url TEXT,
    verified_at DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT course_equivalency_target_same_plan
        FOREIGN KEY (target_course_id, curriculum_version_id)
        REFERENCES curriculum_courses(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT course_equivalency_code_unique
        UNIQUE (target_course_id, equivalent_code),
    CONSTRAINT course_equivalency_not_self
        CHECK (equivalent_course_id IS NULL OR equivalent_course_id <> target_course_id)
);

CREATE TABLE curriculum_elective_slots (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    curriculum_version_id BIGINT NOT NULL
        REFERENCES curriculum_versions(id) ON DELETE RESTRICT,
    code VARCHAR(40) NOT NULL,
    name VARCHAR(160) NOT NULL,
    suggested_semester SMALLINT NOT NULL,
    required_course_count SMALLINT NOT NULL DEFAULT 1,
    nominal_credits NUMERIC(5, 2) NOT NULL,
    source_description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT elective_slot_semester_positive CHECK (suggested_semester > 0),
    CONSTRAINT elective_slot_course_count_positive CHECK (required_course_count > 0),
    CONSTRAINT elective_slot_credits_nonnegative CHECK (nominal_credits >= 0),
    CONSTRAINT elective_slot_code_unique UNIQUE (curriculum_version_id, code),
    CONSTRAINT elective_slot_id_version_unique UNIQUE (id, curriculum_version_id)
);

CREATE TABLE elective_slot_courses (
    elective_slot_id BIGINT NOT NULL,
    curriculum_version_id BIGINT NOT NULL,
    curriculum_course_id BIGINT NOT NULL,
    PRIMARY KEY (elective_slot_id, curriculum_course_id),
    CONSTRAINT elective_slot_course_slot_same_plan
        FOREIGN KEY (elective_slot_id, curriculum_version_id)
        REFERENCES curriculum_elective_slots(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT elective_slot_course_course_same_plan
        FOREIGN KEY (curriculum_course_id, curriculum_version_id)
        REFERENCES curriculum_courses(id, curriculum_version_id) ON DELETE RESTRICT,
    CONSTRAINT elective_slot_course_option_unique
        UNIQUE (elective_slot_id, curriculum_version_id, curriculum_course_id)
);

CREATE TABLE academic_terms (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    academic_year SMALLINT NOT NULL,
    term_code VARCHAR(30) NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    starts_on DATE,
    ends_on DATE,
    dates_are_approximate BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT academic_term_dates_valid
        CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on),
    CONSTRAINT academic_term_dates_paired
        CHECK ((starts_on IS NULL) = (ends_on IS NULL)),
    CONSTRAINT academic_term_code_allowed
        CHECK (term_code IN ('first_semester', 'summer', 'second_semester')),
    CONSTRAINT academic_term_year_code_unique UNIQUE (academic_year, term_code)
);

CREATE TABLE student_curricula (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_user_id BIGINT NOT NULL REFERENCES students(user_id) ON DELETE RESTRICT,
    career_id BIGINT NOT NULL,
    curriculum_version_id BIGINT NOT NULL,
    supersedes_student_curriculum_id BIGINT,
    transition_reason VARCHAR(30),
    started_on DATE NOT NULL DEFAULT CURRENT_DATE,
    ended_on DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT student_curriculum_dates_valid
        CHECK (ended_on IS NULL OR ended_on >= started_on),
    CONSTRAINT student_curriculum_version_matches_career
        FOREIGN KEY (curriculum_version_id, career_id)
        REFERENCES curriculum_versions(id, career_id) ON DELETE RESTRICT,
    CONSTRAINT student_curriculum_id_version_unique
        UNIQUE (id, curriculum_version_id),
    CONSTRAINT student_curriculum_id_user_unique
        UNIQUE (id, student_user_id),
    CONSTRAINT student_curriculum_predecessor_same_student
        FOREIGN KEY (supersedes_student_curriculum_id, student_user_id)
        REFERENCES student_curricula(id, student_user_id) ON DELETE RESTRICT,
    CONSTRAINT student_curriculum_not_own_predecessor
        CHECK (supersedes_student_curriculum_id IS NULL OR supersedes_student_curriculum_id <> id),
    CONSTRAINT student_curriculum_transition_reason_allowed
        CHECK (
            transition_reason IS NULL
            OR transition_reason IN ('plan_update', 'student_request', 'correction', 'other')
        ),
    CONSTRAINT student_curriculum_transition_fields_together
        CHECK (
            (supersedes_student_curriculum_id IS NULL AND transition_reason IS NULL)
            OR (supersedes_student_curriculum_id IS NOT NULL AND transition_reason IS NOT NULL)
        )
);

CREATE UNIQUE INDEX student_one_active_curriculum
    ON student_curricula (student_user_id, career_id)
    WHERE ended_on IS NULL;

CREATE UNIQUE INDEX student_curriculum_one_successor
    ON student_curricula (supersedes_student_curriculum_id)
    WHERE supersedes_student_curriculum_id IS NOT NULL;

CREATE TABLE student_course_attempts (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_curriculum_id BIGINT NOT NULL,
    curriculum_version_id BIGINT NOT NULL,
    curriculum_course_id BIGINT NOT NULL,
    academic_term_id BIGINT NOT NULL REFERENCES academic_terms(id) ON DELETE RESTRICT,
    attempt_number SMALLINT NOT NULL,
    status VARCHAR(20) NOT NULL,
    numeric_grade NUMERIC(6, 2),
    grade_label VARCHAR(20),
    started_on DATE NOT NULL DEFAULT CURRENT_DATE,
    completed_on DATE,
    source VARCHAR(20) NOT NULL DEFAULT 'manual',
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT student_attempt_positive_number CHECK (attempt_number > 0),
    CONSTRAINT student_attempt_status_allowed
        CHECK (status IN ('in_progress', 'passed', 'failed', 'withdrawn', 'incomplete')),
    CONSTRAINT student_attempt_source_allowed CHECK (source IN ('manual', 'imported', 'admin')),
    CONSTRAINT student_attempt_dates_valid
        CHECK (completed_on IS NULL OR completed_on >= started_on),
    CONSTRAINT student_attempt_terminal_status_has_completion_date
        CHECK (status NOT IN ('passed', 'failed', 'withdrawn') OR completed_on IS NOT NULL),
    CONSTRAINT student_attempt_student_curriculum_same_version
        FOREIGN KEY (student_curriculum_id, curriculum_version_id)
        REFERENCES student_curricula(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT student_attempt_course_same_version
        FOREIGN KEY (curriculum_course_id, curriculum_version_id)
        REFERENCES curriculum_courses(id, curriculum_version_id) ON DELETE RESTRICT,
    CONSTRAINT student_attempt_number_unique
        UNIQUE (student_curriculum_id, curriculum_course_id, attempt_number),
    CONSTRAINT student_attempt_id_context_unique
        UNIQUE (id, student_curriculum_id, curriculum_version_id, curriculum_course_id)
);

CREATE TABLE student_elective_slot_completions (
    student_curriculum_id BIGINT NOT NULL,
    curriculum_version_id BIGINT NOT NULL,
    elective_slot_id BIGINT NOT NULL,
    curriculum_course_id BIGINT NOT NULL,
    attempt_id BIGINT NOT NULL UNIQUE,
    completed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (student_curriculum_id, elective_slot_id),
    CONSTRAINT student_elective_completion_student_same_plan
        FOREIGN KEY (student_curriculum_id, curriculum_version_id)
        REFERENCES student_curricula(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT student_elective_completion_slot_same_plan
        FOREIGN KEY (elective_slot_id, curriculum_version_id)
        REFERENCES curriculum_elective_slots(id, curriculum_version_id) ON DELETE RESTRICT,
    CONSTRAINT student_elective_completion_course_is_option
        FOREIGN KEY (elective_slot_id, curriculum_version_id, curriculum_course_id)
        REFERENCES elective_slot_courses(elective_slot_id, curriculum_version_id, curriculum_course_id)
        ON DELETE RESTRICT,
    CONSTRAINT student_elective_completion_attempt_matches
        FOREIGN KEY (attempt_id, student_curriculum_id, curriculum_version_id, curriculum_course_id)
        REFERENCES student_course_attempts(id, student_curriculum_id, curriculum_version_id, curriculum_course_id)
        ON DELETE RESTRICT
);

CREATE TABLE student_course_recognitions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_curriculum_id BIGINT NOT NULL,
    curriculum_version_id BIGINT NOT NULL,
    target_course_id BIGINT NOT NULL,
    recognition_type VARCHAR(30) NOT NULL,
    source_attempt_id BIGINT REFERENCES student_course_attempts(id) ON DELETE RESTRICT,
    origin_institution VARCHAR(200),
    origin_course_code VARCHAR(30),
    origin_course_name VARCHAR(200),
    recognized_credits NUMERIC(5, 2),
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    decision_date DATE,
    decision_reference TEXT,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT student_recognition_type_allowed
        CHECK (recognition_type IN ('curriculum_equivalence', 'external_convalidation')),
    CONSTRAINT student_recognition_status_allowed
        CHECK (status IN ('pending', 'approved', 'rejected')),
    CONSTRAINT student_recognition_credits_nonnegative
        CHECK (recognized_credits IS NULL OR recognized_credits >= 0),
    CONSTRAINT student_recognition_student_same_plan
        FOREIGN KEY (student_curriculum_id, curriculum_version_id)
        REFERENCES student_curricula(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT student_recognition_target_same_plan
        FOREIGN KEY (target_course_id, curriculum_version_id)
        REFERENCES curriculum_courses(id, curriculum_version_id) ON DELETE RESTRICT
);

CREATE UNIQUE INDEX student_one_approved_recognition_per_course
    ON student_course_recognitions (student_curriculum_id, target_course_id)
    WHERE status = 'approved';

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
    elective_slot_id BIGINT,
    position SMALLINT,
    added_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (study_plan_id, curriculum_course_id),
    CONSTRAINT study_plan_course_plan_same_version
        FOREIGN KEY (study_plan_id, curriculum_version_id)
        REFERENCES study_plans(id, curriculum_version_id) ON DELETE CASCADE,
    CONSTRAINT study_plan_course_course_same_version
        FOREIGN KEY (curriculum_course_id, curriculum_version_id)
        REFERENCES curriculum_courses(id, curriculum_version_id) ON DELETE RESTRICT,
    CONSTRAINT study_plan_course_elective_option
        FOREIGN KEY (elective_slot_id, curriculum_version_id, curriculum_course_id)
        REFERENCES elective_slot_courses(elective_slot_id, curriculum_version_id, curriculum_course_id)
        ON DELETE RESTRICT,
    CONSTRAINT study_plan_course_position_positive CHECK (position IS NULL OR position > 0)
);

CREATE INDEX curriculum_courses_version_semester_idx
    ON curriculum_courses (curriculum_version_id, suggested_semester);
CREATE INDEX course_requirement_groups_target_idx
    ON course_requirement_groups (target_course_id);
CREATE INDEX course_requirement_options_course_idx
    ON course_requirement_options (required_course_id);
CREATE INDEX curriculum_course_equivalencies_code_idx
    ON curriculum_course_equivalencies (equivalent_code);
CREATE INDEX elective_slot_courses_course_idx
    ON elective_slot_courses (curriculum_course_id);
CREATE INDEX student_curricula_student_idx
    ON student_curricula (student_user_id);
CREATE INDEX student_attempts_curriculum_course_idx
    ON student_course_attempts (student_curriculum_id, curriculum_course_id);
CREATE INDEX student_attempts_term_idx
    ON student_course_attempts (academic_term_id);
CREATE INDEX student_recognitions_target_idx
    ON student_course_recognitions (student_curriculum_id, target_course_id);
CREATE INDEX study_plans_term_idx
    ON study_plans (academic_term_id);
