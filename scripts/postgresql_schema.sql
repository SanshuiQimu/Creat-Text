-- 化学智能题库 PostgreSQL 初始化脚本（由 SQLAlchemy metadata 自动生成）

-- 使用前请先创建数据库：CREATE DATABASE chem_bank;

-- 应用会自动建表，本脚本用于手工初始化或审查数据库结构。

BEGIN;


CREATE TABLE announcements (
	id SERIAL NOT NULL, 
	title VARCHAR(200) NOT NULL, 
	content TEXT, 
	is_active BOOLEAN, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id)
);


CREATE TABLE import_batches (
	id SERIAL NOT NULL, 
	file_name VARCHAR(300) NOT NULL, 
	file_type VARCHAR(40), 
	source_name VARCHAR(200), 
	source_url VARCHAR(1000), 
	license_type VARCHAR(100), 
	permission_status VARCHAR(30), 
	rights_confirmed BOOLEAN, 
	status VARCHAR(30), 
	total_count INTEGER, 
	approved_count INTEGER, 
	notes TEXT, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id)
);


CREATE TABLE knowledge_points (
	id SERIAL NOT NULL, 
	code VARCHAR(30) NOT NULL, 
	name VARCHAR(80) NOT NULL, 
	category VARCHAR(40), 
	grade VARCHAR(20), 
	description TEXT, 
	syllabus JSON, 
	sort_order INTEGER, 
	is_topic BOOLEAN, 
	updated_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id)
);

CREATE UNIQUE INDEX ix_knowledge_points_name ON knowledge_points (name);

CREATE UNIQUE INDEX ix_knowledge_points_code ON knowledge_points (code);


CREATE TABLE papers (
	id SERIAL NOT NULL, 
	name VARCHAR(200) NOT NULL, 
	school_name VARCHAR(120), 
	exam_type VARCHAR(50), 
	grade VARCHAR(20), 
	duration_minutes INTEGER, 
	total_score FLOAT, 
	mode VARCHAR(20), 
	smart_config JSON, 
	status VARCHAR(30), 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	updated_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id)
);

CREATE INDEX ix_papers_created_at ON papers (created_at);


CREATE TABLE questions (
	question_id SERIAL NOT NULL, 
	code VARCHAR(30), 
	content TEXT NOT NULL, 
	content_text TEXT, 
	options JSON, 
	question_type VARCHAR(40) NOT NULL, 
	grade VARCHAR(20) NOT NULL, 
	difficulty VARCHAR(20) NOT NULL, 
	correct_answer TEXT, 
	analysis TEXT, 
	analysis_meta JSON, 
	ai_analysis_draft TEXT, 
	ai_analysis_status VARCHAR(30), 
	ai_analysis_provider VARCHAR(80), 
	score FLOAT, 
	source_name VARCHAR(200), 
	source_category VARCHAR(50), 
	source_url VARCHAR(1000), 
	province VARCHAR(40), 
	exam_type VARCHAR(40), 
	exam_zone VARCHAR(40), 
	year INTEGER, 
	license_type VARCHAR(100), 
	permission_status VARCHAR(30), 
	review_status VARCHAR(30), 
	images JSON, 
	origin_channel VARCHAR(30), 
	is_public BOOLEAN, 
	view_count INTEGER, 
	favorite_count INTEGER, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	updated_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (question_id)
);

CREATE INDEX ix_question_public_filter ON questions (review_status, permission_status, grade, question_type, difficulty);

CREATE UNIQUE INDEX ix_questions_code ON questions (code);

CREATE INDEX ix_questions_permission_status ON questions (permission_status);

CREATE INDEX ix_questions_ai_analysis_status ON questions (ai_analysis_status);

CREATE INDEX ix_questions_difficulty ON questions (difficulty);

CREATE INDEX ix_questions_created_at ON questions (created_at);

CREATE INDEX ix_questions_question_type ON questions (question_type);

CREATE INDEX ix_questions_content_text ON questions (content_text);

CREATE INDEX ix_questions_source_category ON questions (source_category);

CREATE INDEX ix_questions_exam_zone ON questions (exam_zone);

CREATE INDEX ix_questions_origin_channel ON questions (origin_channel);

CREATE INDEX ix_questions_review_status ON questions (review_status);

CREATE INDEX ix_questions_updated_at ON questions (updated_at);

CREATE INDEX ix_questions_grade ON questions (grade);


CREATE TABLE sources (
	id SERIAL NOT NULL, 
	name VARCHAR(200) NOT NULL, 
	url VARCHAR(1000), 
	source_category VARCHAR(50), 
	source_type VARCHAR(50), 
	license_type VARCHAR(100), 
	permission_status VARCHAR(30), 
	rate_limit_seconds FLOAT, 
	enabled BOOLEAN, 
	notes TEXT, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id)
);


CREATE TABLE system_settings (
	key VARCHAR(100) NOT NULL, 
	value JSON, 
	updated_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (key)
);


CREATE TABLE users (
	id SERIAL NOT NULL, 
	name VARCHAR(80) NOT NULL, 
	role VARCHAR(30), 
	school VARCHAR(120), 
	grade VARCHAR(20), 
	class_name VARCHAR(40), 
	avatar VARCHAR(300), 
	password_hash VARCHAR(256), 
	settings JSON, 
	is_active BOOLEAN, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id)
);


CREATE TABLE attempts (
	id SERIAL NOT NULL, 
	paper_id INTEGER, 
	title VARCHAR(200), 
	status VARCHAR(30), 
	started_at TIMESTAMP WITHOUT TIME ZONE, 
	submitted_at TIMESTAMP WITHOUT TIME ZONE, 
	duration_seconds INTEGER, 
	total_score FLOAT, 
	score FLOAT, 
	knowledge_stats JSON, 
	PRIMARY KEY (id), 
	FOREIGN KEY(paper_id) REFERENCES papers (id) ON DELETE SET NULL
);

CREATE INDEX ix_attempts_status ON attempts (status);


CREATE TABLE crawl_tasks (
	id SERIAL NOT NULL, 
	name VARCHAR(200) NOT NULL, 
	start_url VARCHAR(1000) NOT NULL, 
	allowed_domains JSON, 
	license_type VARCHAR(100) NOT NULL, 
	rights_confirmed BOOLEAN, 
	source_name VARCHAR(200), 
	max_pages INTEGER, 
	interval_seconds FLOAT, 
	status VARCHAR(30), 
	cursor INTEGER, 
	queue JSON, 
	visited JSON, 
	completed_count INTEGER, 
	failed_count INTEGER, 
	failed_urls JSON, 
	retry_count INTEGER, 
	last_error TEXT, 
	batch_id INTEGER, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	updated_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(batch_id) REFERENCES import_batches (id) ON DELETE SET NULL
);


CREATE TABLE favorites (
	id SERIAL NOT NULL, 
	question_id INTEGER, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(question_id) REFERENCES questions (question_id) ON DELETE CASCADE
);

CREATE UNIQUE INDEX ix_favorites_question_id ON favorites (question_id);


CREATE TABLE import_items (
	id SERIAL NOT NULL, 
	batch_id INTEGER, 
	content TEXT, 
	options JSON, 
	question_type VARCHAR(40), 
	grade VARCHAR(20), 
	difficulty VARCHAR(20), 
	knowledge_point_names JSON, 
	correct_answer TEXT, 
	analysis TEXT, 
	analysis_ai_generated BOOLEAN, 
	score FLOAT, 
	images JSON, 
	review_status VARCHAR(30), 
	review_notes TEXT, 
	duplicate_of INTEGER, 
	similarity FLOAT, 
	completeness JSON, 
	approved_question_id INTEGER, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(batch_id) REFERENCES import_batches (id) ON DELETE CASCADE, 
	FOREIGN KEY(duplicate_of) REFERENCES questions (question_id) ON DELETE SET NULL, 
	FOREIGN KEY(approved_question_id) REFERENCES questions (question_id) ON DELETE SET NULL
);

CREATE INDEX ix_import_items_review_status ON import_items (review_status);

CREATE INDEX ix_import_items_batch_id ON import_items (batch_id);


CREATE TABLE license_records (
	id SERIAL NOT NULL, 
	question_id INTEGER, 
	source_id INTEGER, 
	license_type VARCHAR(100) NOT NULL, 
	permission_status VARCHAR(30), 
	proof_note TEXT, 
	proof_file VARCHAR(500), 
	valid_from VARCHAR(20), 
	valid_until VARCHAR(20), 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(question_id) REFERENCES questions (question_id) ON DELETE CASCADE, 
	FOREIGN KEY(source_id) REFERENCES sources (id) ON DELETE SET NULL
);

CREATE INDEX ix_license_records_question_id ON license_records (question_id);


CREATE TABLE paper_questions (
	id SERIAL NOT NULL, 
	paper_id INTEGER, 
	question_id INTEGER, 
	order_index INTEGER, 
	score FLOAT, 
	section_name VARCHAR(60), 
	PRIMARY KEY (id), 
	FOREIGN KEY(paper_id) REFERENCES papers (id) ON DELETE CASCADE, 
	FOREIGN KEY(question_id) REFERENCES questions (question_id) ON DELETE RESTRICT
);

CREATE INDEX ix_paper_questions_paper_id ON paper_questions (paper_id);

CREATE INDEX ix_paper_questions_question_id ON paper_questions (question_id);


CREATE TABLE question_knowledge_points (
	question_id INTEGER NOT NULL, 
	knowledge_point_id INTEGER NOT NULL, 
	PRIMARY KEY (question_id, knowledge_point_id), 
	FOREIGN KEY(question_id) REFERENCES questions (question_id) ON DELETE CASCADE, 
	FOREIGN KEY(knowledge_point_id) REFERENCES knowledge_points (id) ON DELETE CASCADE
);


CREATE TABLE attempt_answers (
	id SERIAL NOT NULL, 
	attempt_id INTEGER, 
	question_id INTEGER, 
	order_index INTEGER, 
	max_score FLOAT, 
	user_answer TEXT, 
	auto_score FLOAT, 
	manual_score FLOAT, 
	is_correct BOOLEAN, 
	graded BOOLEAN, 
	updated_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	CONSTRAINT uq_attempt_question UNIQUE (attempt_id, question_id), 
	FOREIGN KEY(attempt_id) REFERENCES attempts (id) ON DELETE CASCADE, 
	FOREIGN KEY(question_id) REFERENCES questions (question_id) ON DELETE CASCADE
);

CREATE INDEX ix_attempt_answers_attempt_id ON attempt_answers (attempt_id);


CREATE TABLE crawl_logs (
	id SERIAL NOT NULL, 
	task_id INTEGER, 
	level VARCHAR(20), 
	url VARCHAR(1000), 
	message TEXT, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(task_id) REFERENCES crawl_tasks (id) ON DELETE CASCADE
);

CREATE INDEX ix_crawl_logs_task_id ON crawl_logs (task_id);


CREATE TABLE wrong_questions (
	id SERIAL NOT NULL, 
	question_id INTEGER, 
	wrong_count INTEGER, 
	last_attempt_id INTEGER, 
	note TEXT, 
	mastered BOOLEAN, 
	updated_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(question_id) REFERENCES questions (question_id) ON DELETE CASCADE, 
	FOREIGN KEY(last_attempt_id) REFERENCES attempts (id) ON DELETE SET NULL
);

CREATE UNIQUE INDEX ix_wrong_questions_question_id ON wrong_questions (question_id);

COMMIT;
