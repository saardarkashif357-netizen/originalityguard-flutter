create extension if not exists "uuid-ossp";

create table if not exists profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  email text not null,
  role text not null check (role in ('admin','teacher','student')),
  reg_no text not null unique,
  created_at timestamptz default now()
);

create table if not exists courses (
  id uuid primary key default uuid_generate_v4(),
  teacher_id uuid references profiles(id) on delete set null,
  course_name text not null,
  course_code text,
  semester text,
  created_at timestamptz default now()
);

create table if not exists class_rooms (
  id uuid primary key default uuid_generate_v4(),
  class_name text not null,
  department text,
  semester text,
  section text,
  session text,
  created_at timestamptz default now()
);

create table if not exists assessments (
  id uuid primary key,
  teacher_id uuid references profiles(id) on delete cascade,
  title text not null,
  slug text not null unique,
  assessment_type text not null,
  course_name text,
  class_name text,
  start_time timestamptz,
  end_time timestamptz,
  question_file_url text,
  question_file_name text,
  allowed_file_types text default 'pdf,docx,txt',
  total_marks int default 100,
  max_attempts int default 1,
  strict_mode boolean default true,
  instructions text,
  created_at timestamptz default now()
);

create table if not exists submissions (
  id uuid primary key,
  assessment_id uuid references assessments(id) on delete cascade,
  student_id uuid references profiles(id) on delete set null,
  student_name text not null,
  reg_no text not null,
  email text,
  file_url text,
  file_name text,
  extracted_text text,
  submitted_at timestamptz default now(),
  is_late boolean default false,
  status text default 'submitted'
);

create table if not exists source_documents (
  id uuid primary key default uuid_generate_v4(),
  title text not null,
  source_type text default 'manual',
  content text not null,
  created_at timestamptz default now()
);

create table if not exists reports (
  id uuid primary key default uuid_generate_v4(),
  submission_id uuid references submissions(id) on delete cascade unique,
  plagiarism_score numeric default 0,
  ai_probability numeric default 0,
  originality_score numeric default 100,
  risk_level text default 'safe',
  remarks text,
  matched_sentences jsonb default '[]',
  recommendations jsonb default '[]',
  raw_details jsonb default '{}',
  created_at timestamptz default now()
);

alter table profiles enable row level security;
alter table courses enable row level security;
alter table class_rooms enable row level security;
alter table assessments enable row level security;
alter table submissions enable row level security;
alter table reports enable row level security;
alter table source_documents enable row level security;

drop policy if exists profiles_select on profiles;
create policy profiles_select on profiles for select using (auth.role() = 'authenticated');
drop policy if exists profiles_insert on profiles;
create policy profiles_insert on profiles for insert with check (auth.role() = 'authenticated');

drop policy if exists courses_all on courses;
create policy courses_all on courses for all using (auth.role()='authenticated') with check (auth.role()='authenticated');

drop policy if exists classes_all on class_rooms;
create policy classes_all on class_rooms for all using (auth.role()='authenticated') with check (auth.role()='authenticated');

drop policy if exists assessments_select on assessments;
create policy assessments_select on assessments for select using (auth.role()='authenticated');
drop policy if exists assessments_insert on assessments;
create policy assessments_insert on assessments for insert with check (auth.uid()=teacher_id);

drop policy if exists submissions_select on submissions;
create policy submissions_select on submissions for select using (
  auth.uid()=student_id
  or exists(select 1 from assessments a where a.id=submissions.assessment_id and a.teacher_id=auth.uid())
  or exists(select 1 from profiles p where p.id=auth.uid() and p.role='admin')
);
drop policy if exists submissions_insert on submissions;
create policy submissions_insert on submissions for insert with check (auth.uid()=student_id);

drop policy if exists reports_select on reports;
create policy reports_select on reports for select using (
  exists(select 1 from submissions s where s.id=reports.submission_id and s.student_id=auth.uid())
  or exists(select 1 from submissions s join assessments a on a.id=s.assessment_id where s.id=reports.submission_id and a.teacher_id=auth.uid())
  or exists(select 1 from profiles p where p.id=auth.uid() and p.role='admin')
);

drop policy if exists source_docs_select on source_documents;
create policy source_docs_select on source_documents for select using (auth.role()='authenticated');

insert into source_documents (title, source_type, content)
values
('Academic Integrity Policy', 'sample', 'Students must submit original work. Copying from internet sources or another student without citation is academic misconduct. AI generated work must be declared when required by the teacher.'),
('Operating System Notes', 'sample', 'An operating system manages hardware resources, process scheduling, memory management, file systems and user interaction.')
on conflict do nothing;
