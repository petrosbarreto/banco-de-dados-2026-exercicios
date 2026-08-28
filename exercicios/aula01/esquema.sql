CREATE TABLE titulo (
  titulo_id   INTEGER PRIMARY KEY,
  nome        TEXT    NOT NULL,
  autor       TEXT    NOT NULL,
  isbn        TEXT    UNIQUE
);

CREATE TABLE exemplar (
  codigo      TEXT    PRIMARY KEY,
  titulo_id   INTEGER NOT NULL REFERENCES titulo(titulo_id),
  situacao    TEXT    NOT NULL
);

CREATE TABLE leitor (
  leitor_id   INTEGER PRIMARY KEY,
  nome        TEXT    NOT NULL,
  telefone    TEXT,
  categoria   TEXT    NOT NULL
);

CREATE TABLE emprestimo (
  emprestimo_id    INTEGER PRIMARY KEY,
  codigo_exemplar  TEXT    NOT NULL REFERENCES exemplar(codigo),
  leitor_id        INTEGER NOT NULL REFERENCES leitor(leitor_id),
  data_emprestimo  DATE    NOT NULL,
  data_prevista    DATE    NOT NULL,
  data_devolucao   DATE
);