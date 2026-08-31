
PRAGMA foreign_keys = ON;
INSERT INTO titulo (titulo_id, nome, autor, isbn) VALUES
  (1, 'Vidas Secas', 'Graciliano Ramos', '9788501000000'),
  (2, 'O Cortiço', 'Aluísio Azevedo', '9788501000017'),
  (3, 'Grande Sertão: Veredas', 'João Guimarães Rosa', '9788501000024');

INSERT INTO exemplar (codigo, titulo_id, situacao) VALUES
  ('EX-00412', 1, 'emprestado'),
  ('EX-01180', 1, 'emprestado'),
  ('EX-02901', 2, 'emprestado'),
  ('EX-00733', 3, 'disponivel');

INSERT INTO leitor (leitor_id, nome, telefone, categoria) VALUES
  (1, 'Ana Souza', '81 99000-1122', 'estudante'),
  (2, 'Bruno Lima', '81 99000-3344', 'comum'),
  (3, 'Carla Dias', '81 99000-5566', 'professor'),
  (4, 'Diego Melo', '81 99000-7788', 'infantil');

INSERT INTO emprestimo
  (emprestimo_id, codigo_exemplar, leitor_id, data_emprestimo, data_prevista, data_devolucao) VALUES
  (1, 'EX-00412', 1, '2026-08-03', '2026-08-17', NULL),
  (2, 'EX-01180', 2, '2026-08-04', '2026-08-18', NULL),
  (3, 'EX-02901', 1, '2026-08-05', '2026-08-19', NULL),
  (4, 'EX-00733', 3, '2026-08-06', '2026-09-06', '2026-08-15');
