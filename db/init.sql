CREATE TABLE IF NOT EXISTS tasks (
  id          SERIAL PRIMARY KEY,
  title       VARCHAR(255) NOT NULL,
  description TEXT,
  status      VARCHAR(50)  NOT NULL DEFAULT 'todo'
                CHECK (status IN ('todo', 'in-progress', 'done')),
  priority    VARCHAR(50)  NOT NULL DEFAULT 'medium'
                CHECK (priority IN ('low', 'medium', 'high')),
  due_date    DATE,
  created_at  TIMESTAMP    NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMP    NOT NULL DEFAULT NOW()
);

INSERT INTO tasks (title, description, status, priority, due_date) VALUES
  ('Setup design system',      'Configure Tailwind CSS, fonts and base components',  'done',        'high',   '2026-05-10'),
  ('REST API integration',     'Connect Flutter frontend with Express backend',       'in-progress', 'high',   '2026-05-22'),
  ('Mobile responsiveness',    'Make all pages fully responsive on small screens',   'in-progress', 'medium', '2026-05-30'),
  ('User authentication',      'Implement JWT login/register flow',                  'todo',        'high',   '2026-05-28'),
  ('Deploy to production',     'Configure CI/CD pipeline and deploy to VPS',         'todo',        'high',   '2026-06-01'),
  ('Dashboard analytics',      'Add graphs and KPI summary cards',                   'todo',        'medium', '2026-06-05'),
  ('Write unit tests',         'Reach 80% coverage with Flutter test',               'todo',        'low',    '2026-06-15'),
  ('Dark mode support',        'Implement theme toggle with Flutter ThemeData',       'todo',        'low',    '2026-06-20');
