-- HireHub SQLite database schema
-- Run this script using the SQLite CLI or a SQLite GUI such as DB Browser for SQLite.
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS Users (
    user_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT NOT NULL COLLATE NOCASE UNIQUE,
    password_hash TEXT NOT NULL,
    password_salt TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('CANDIDATE','RECRUITER','ADMIN')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS Candidates (
    user_id INTEGER PRIMARY KEY,
    phone TEXT,
    qualification TEXT,
    skills TEXT,
    experience_years INTEGER NOT NULL DEFAULT 0 CHECK (experience_years >= 0),
    location TEXT,
    resume_path TEXT,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Recruiters (
    user_id INTEGER PRIMARY KEY,
    company_name TEXT NOT NULL,
    company_website TEXT,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Jobs (
    job_id INTEGER PRIMARY KEY AUTOINCREMENT,
    recruiter_id INTEGER NOT NULL,
    job_title TEXT NOT NULL,
    description TEXT,
    required_skills TEXT,
    location TEXT,
    salary REAL CHECK (salary IS NULL OR salary >= 0),
    min_experience INTEGER NOT NULL DEFAULT 0 CHECK (min_experience >= 0),
    status TEXT NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN','CLOSED')),
    posted_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (recruiter_id) REFERENCES Recruiters(user_id)
);

CREATE TABLE IF NOT EXISTS Applications (
    application_id INTEGER PRIMARY KEY AUTOINCREMENT,
    candidate_id INTEGER NOT NULL,
    job_id INTEGER NOT NULL,
    status TEXT NOT NULL DEFAULT 'APPLIED'
        CHECK (status IN ('APPLIED','SHORTLISTED','REJECTED','SELECTED')),
    applied_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (candidate_id) REFERENCES Candidates(user_id),
    FOREIGN KEY (job_id) REFERENCES Jobs(job_id),
    UNIQUE(candidate_id, job_id)
);

CREATE TABLE IF NOT EXISTS Interviews (
    interview_id INTEGER PRIMARY KEY AUTOINCREMENT,
    application_id INTEGER NOT NULL,
    interview_date TEXT NOT NULL,
    interview_mode TEXT NOT NULL CHECK (interview_mode IN ('ONLINE','OFFLINE')),
    meeting_link TEXT,
    interview_status TEXT NOT NULL DEFAULT 'SCHEDULED'
        CHECK (interview_status IN ('SCHEDULED','COMPLETED','CANCELLED')),
    FOREIGN KEY (application_id) REFERENCES Applications(application_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_jobs_title ON Jobs(job_title);
CREATE INDEX IF NOT EXISTS idx_jobs_location ON Jobs(location);
CREATE INDEX IF NOT EXISTS idx_applications_status ON Applications(status);
