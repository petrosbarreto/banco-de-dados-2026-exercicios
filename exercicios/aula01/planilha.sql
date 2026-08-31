PRAGMA foreign_keys = ON;


CREATE TABLE erros (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    comando TEXT NOT NULL,
    mensagem TEXT NOT NULL,
    restricao_impedida TEXT NOT NULL
);
INSERT INTO exemplar (codigo, titulo_id, situacao)
VALUES ('EX-99999', 999, 'disponivel');
INSERT INTO erros (comando, mensagem, restricao_impedida)
VALUES (
    'INSERT INTO exemplar (codigo, titulo_id, situacao) VALUES (''EX-99999'', 999, ''disponivel'');',
    'SQL Error [19]: [SQLITE_CONSTRAINT_FOREIGNKEY] A foreign key constraint failed',
    'Tentativa de inserir chave estrangeira inexistente na tabela'
);

INSERT INTO titulo (titulo_id, nome, autor, isbn)
VALUES (4, 'Vidas Secas (reimpressao)', 'Graciliano Ramos', '9788501000000');

INSERT INTO erros (comando, mensagem, restricao_impedida)
VALUES (
    'INSERT INTO titulo (titulo_id, nome, autor, isbn) VALUES (4, ''Vidas Secas (reimpressao)'', ''Graciliano Ramos'', ''9788501000000'');',
    'SQL Error [19]: [SQLITE_CONSTRAINT_UNIQUE] A UNIQUE constraint failed (UNIQUE constraint failed: titulo.isbn)',
    'Tentativa de cadastrar um ISBN que já existe na tabela, sendo ela um valor unico'
);

INSERT INTO emprestimo (emprestimo_id, codigo_exemplar, leitor_id, data_emprestimo, data_prevista)
VALUES (5, 'EX-00733', NULL, '2026-08-20', '2026-09-03');


INSERT INTO erros (comando, mensagem, restricao_impedida)
VALUES (
    'INSERT INTO emprestimo (emprestimo_id, codigo_exemplar, leitor_id, data_emprestimo, data_prevista) VALUES (5, ''EX-00733'', NULL, ''2026-08-20'', ''2026-09-03'');',
    'SQL Error [19]: [SQLITE_CONSTRAINT_NOTNULL] A NOT NULL constraint failed (NOT NULL constraint failed: emprestimo.leitor_id)',
    'Tentativa de salvar sem informar o leitor'
);

DELETE FROM titulo WHERE titulo_id = 1;

INSERT INTO erros (comando, mensagem, restricao_impedida)
VALUES (
    'DELETE FROM titulo WHERE titulo_id = 1;',
    'SQL Error [19]: [SQLITE_CONSTRAINT_FOREIGNKEY] A foreign key constraint failed (FOREIGN KEY constraint failed)',
    'Tentativa de apagar um título que possui registro que depende dele'
);





SELECT codigo_exemplar, leitor_id
FROM emprestimo
WHERE codigo_exemplar = 'EX-00412' AND data_devolucao IS NULL;


INSERT INTO emprestimo
  (emprestimo_id, codigo_exemplar, leitor_id, data_emprestimo, data_prevista, data_devolucao)
VALUES (6, 'EX-00412', 2, '2026-08-10', '2026-08-24', NULL);
INSERT INTO erros (comando, mensagem, restricao_impedida)
VALUES (
    'INSERT INTO emprestimo (
        emprestimo_id, 
        codigo_exemplar, 
        leitor_id, 
        data_emprestimo, 
        data_prevista, 
        data_devolucao
    ) VALUES (
        6, 
        ''EX-00412'', 
        2, 
        ''2026-08-10'', 
        ''2026-08-24'', 
        NULL
    );',
    'Nenhum erro retornado',
    'Nenhuma das restrições declaradas impediu o registro  ' ||
    'Pois elas não possuem conhecimento da regra de negócio do sistema' ||
    'Que diz que nao podem ter 2 registros com o valor nulo. Porem o banco de dados nao tem conhecimento disso'
);
