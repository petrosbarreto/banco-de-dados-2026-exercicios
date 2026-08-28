### Problema 1 — Dois telefones para a mesma leitora

Tipo: Anomalia de atualização.

Onde: Linhas 1, 3, 6 (81 99000-1122) e linha 4 (81 98888-7766).

Por que a estrutura permite: O telefone é atributo do empréstimo, e não do leitor. Nada obriga as linhas do mesmo leitor a concordarem.

Consequência na operação: A biblioteca não sabe para qual número avisar sobre atraso. Vai ligar para o errado em 1 de 4 tentativas.

A prova: 
```sql
SELECT 
    leitor,
    telefone_leitor,
    COUNT(*) AS total
FROM planilha
WHERE leitor IN (
    SELECT leitor 
    FROM planilha 
    GROUP BY leitor 
    HAVING COUNT(DISTINCT telefone_leitor) > 1
)
GROUP BY leitor, telefone_leitor;
```
```text
|leitor   |telefone_leitor|total|
|---------|---------------|-----|
|Ana Souza|81 98888-7766  |1    |
|Ana Souza|81 99000-1122  |3    |
```

### Problema 2 — Nome do mesmo autor gravado de formas diferentes

Tipo: Anomalia de redundância.

Onde: Linhas 1, 2, 6 (Graciliano Ramos) e linha 3 (GRACILIANO RAMOS).

Por que a estrutura permite: O banco de dados aceita qualquer string como parâmetro e não houve uma parametrização de em que formato salvar o nome dos autores.

Consequência na operação: Buscar por um autor pode não trazer todas as obras desse autor no banco de dados, podendo causar erros em contagens, como contar quantos empréstimos teve para cada autor.

A prova:
```sql
SELECT 
    isbn, 
    titulo, 
    GROUP_CONCAT(DISTINCT autor) AS autores_diferentes
FROM planilha
GROUP BY isbn, titulo
HAVING COUNT(DISTINCT autor) > 1;
```
```text
|isbn             |titulo     |autores_diferentes               |
|-----------------|-----------|---------------------------------|
|9,788,501,000,000|Vidas Secas|Graciliano Ramos,GRACILIANO RAMOS|
```

### Problema 3 — Empréstimo duplo do mesmo exemplar na mesma data

Tipo: Anomalia de inserção.

Onde: Linhas 2 e 6, ambos com exemplar EX-01180 em 2026-08-04.

Por que a estrutura permite: É uma regra de negócio o mesmo livro não poder estar em dois lugares diferentes, mas o banco de dados não tem como saber disso.

Consequência na operação: Gera problemas em saber com quem o livro está e, se o livro for devolvido pela pessoa, pode ser que o sistema atualize, mas continue registrando o livro como emprestado.

A prova:
```sql
SELECT codigo_exemplar, titulo, COUNT(*) AS total
FROM planilha
GROUP BY codigo_exemplar, data_emprestimo 
HAVING COUNT(*) > 1;
```
```text
|codigo_exemplar|titulo     |total|
|---------------|-----------|-----|
|EX-01180       |Vidas Secas|2    |
```

### Problema 4 — Cadastro de um empréstimo mas sem os dados do leitor

Tipo: Anomalia de inserção.

Onde: Linha 7.

Por que a estrutura permite: Não existe uma regra para esses campos que não podem ser nulos.

Consequência na operação: Poluição nos registros, podendo gerar erros de contagens de empréstimos.

A prova:
```sql
SELECT 
    codigo_exemplar,
    titulo,  
    leitor
FROM planilha
WHERE leitor IS NULL OR leitor = '';
```
```text
|codigo_exemplar|titulo           |leitor|
|---------------|-----------------|------|
|EX-04120       |Memórias Póstumas|      |
```

### Problema 5 — Redundância excessiva de dados dos livros

Tipo: Anomalia de redundância.

Onde: Em todas as linhas da tabela.

Por que a estrutura permite: Essa estrutura não define os livros com o ISBN, título e autor em uma tabela distinta, tendo que repetir esses dados a cada inserção, e dificultando a modificação de qualquer um dos dados, pois terá que ser atualizado todo o banco de dados.

Consequência na operação: Alto custo de armazenamento, relutância à mudança, custo de processamento.

A prova:
```sql
SELECT 
    isbn,
    titulo,
    autor,
    COUNT(*) AS total
FROM planilha
GROUP BY isbn
HAVING  COUNT(*) > 1;
```
```text
|isbn             |titulo     |autor           |total|
|-----------------|-----------|----------------|-----|
|9,788,501,000,000|Vidas Secas|Graciliano Ramos|4    |
```

### A2

1. Esse problema gera um maior número de empréstimos na analítica.

```sql
SELECT  data_emprestimo,
    COUNT(*) as consultas
from planilha
```
```text
|data_emprestimo|consultas|
|---------------|---------|
|2026-08-03     |7        |
```

Sem a linha:
```text
|data_emprestimo|consultas|
|---------------|---------|
|2026-08-03     |6        |
```

2. Cria uma média mais alta, pois está contando com empréstimos que não existem.

3. A segunda é mais perigosa, pois o erro pode estar silenciosamente em um leitor e não outro, mais difícil de achar e gera mais anomalias.

### Parte B

1 — Armazenamento e Organização

O cenário: A biblioteca tem que ser acessada por vários dispositivos distintos, como o celular ou sistemas operacionais Windows e Linux.

Sem o serviço: O arquivo seria salvo em um formato que apenas o dispositivo que gerou consegue ler e acessar os dados.

Com o serviço: O SGBD organiza os dados em um arquivo com o mesmo padrão, qualquer dispositivo consegue baixar esses arquivos e acessar o banco de dados.

2 — Linguagem de consulta declarativa

Sem o serviço: O desenvolvedor precisa escrever um código diferente com padrões e estruturas diferentes para cada banco de dados, aumentando a complexidade e dificultando alterações.

Com o serviço: Qualquer busca ou mudança no banco de dados segue o mesmo padrão SQL, que facilita e padroniza todas as operações.

3 — Integridade

O cenário: Um funcionário vai registrar um novo empréstimo, porém não sabe os dados do leitor, então deixa em branco para adicionar depois.

Sem o serviço: Dados com anomalia entram no banco de dados, e podem ser esquecidos e gerar erros em contagens e registros.

Com o serviço: A restrição de campos não nulos garante a integridade dos dados.

4 — Controle de Concorrência

O cenário: Dois atendentes diferentes tentam emprestar a mesma cópia do livro para dois leitores diferentes exatamente no mesmo segundo.

Sem o serviço: Ambos veem que o status do exemplar é "disponível". As duas operações de escrita passam e o livro é registrado simultaneamente para duas pessoas, gerando um conflito físico na entrega.

Com o serviço: O SGBD bloqueia esse segundo registro mostrando um erro que o livro não está mais disponível.

5 — Recuperação (Resiliência / Durabilidade)

O cenário: Durante o processo de registro de empréstimo para 10 livros, a energia acaba e a transferência estava em processo.

Sem o serviço: O banco fica corrompido, com apenas uma parte dos livros emprestados e outra parte não foi.

Com o serviço: Ao religar o servidor, o SGBD acessa o log de transações e vê que houve uma alteração não finalizada, então ele faz o rollback para a versão anterior sem nenhum problema.

6 — Segurança e Controle de Acesso

O cenário: Um estagiário vai acessar o banco de dados para colocar um novo empréstimo.

Sem o serviço: Esse estagiário consegue ter acesso a todos os dados registrados no banco de dados, assim como possíveis dados pessoais.

Com o serviço: O SGBD gerencia permissões granulares no nível do banco. Mesmo que ele acesse a base diretamente pelo terminal, o SGBD bloqueia qualquer tentativa de alteração ou leitura de colunas restritas.

### Parte C

E1 — Inserir exemplar de um título que não existe

```sql
INSERT INTO exemplar (codigo, titulo_id, situacao)
VALUES ('EX-99999', 999, 'disponivel');
```
```text
SQL Error [19]: [SQLITE_CONSTRAINT_FOREIGNKEY] A foreign key constraint failed (FOREIGN KEY constraint failed)
```
Anomalia de Inserção: Previne que o banco de dados gere um registro que não está cadastrado.

E2 — Inserir ISBN repetido

```sql
INSERT INTO titulo (titulo_id, nome, autor, isbn)
VALUES (4, 'Vidas Secas (reimpressao)', 'Graciliano Ramos', '9788501000000');
```
```text
SQL Error [19]: [SQLITE_CONSTRAINT_UNIQUE] A UNIQUE constraint failed (UNIQUE constraint failed: titulo.isbn)
```
Anomalia de Inserção: Previne que duas obras diferentes tenham o mesmo código.

E3 — Inserir empréstimo sem leitor

```sql
INSERT INTO emprestimo (emprestimo_id, codigo_exemplar, leitor_id, data_emprestimo, data_prevista)
VALUES (5, 'EX-00733', NULL, '2026-08-20', '2026-09-03');
```
```text
SQL Error [19]: [SQLITE_CONSTRAINT_NOTNULL] A NOT NULL constraint failed (NOT NULL constraint failed: emprestimo.leitor_id)
```
Anomalia de Inserção: Previne a criação de um empréstimo que não existe.

E4 — Apagar um título que tem exemplares

```sql
DELETE FROM titulo WHERE titulo_id = 1;
```
```text
SQL Error [19]: [SQLITE_CONSTRAINT_FOREIGNKEY] A foreign key constraint failed (FOREIGN KEY constraint failed)
```
Anomalia de Exclusão: Previne a quebra do banco de dados ao tentar excluir um registro que depende dele.

### D

D1 — Dias de atraso de um empréstimo: CALCULAR

Decisão: CALCULAR NA CONSULTA.

Justificativa: Só se salva a data no banco de dados, nunca a duração de tempo, pois essa muda a cada segundo/dia.

O que se perde: Para se calcular a quantas pessoas faltam 2 dias de atraso no banco de dados, não é tão simples como só haver o número 2 registrado no banco de dados.

D2 — Valor da multa devida hoje

Decisão: CALCULAR NA CONSULTA.

Justificativa: Uma regra de negócio que pode ser mudada a qualquer momento, ter isso no banco de dados faz necessário diversos updates sempre que a regra mudar.

O que se perde: Necessário um poder de processamento para cada consulta.

D3 — Valor da multa efetivamente cobrada em 12/08

Decisão: ARMAZENAR.

Justificativa: É um fato financeiro histórico. Se o cálculo de multa mudar no futuro, esse dado é independente disso.

O que se perde: Capacidade de recalcular multas para a versão atualizada.

D4 — Data prevista de devolução

Decisão: ARMAZENAR.

Justificativa: Armazena-se a data pois esse campo fica mais flexível para possíveis mudanças, e o cálculo da data de entrega pode ser complexo, por exemplo, não considerar feriados e finais de semana. Atualizar isso para cada instância seria muito trabalhoso. Além de facilitar queries como "quantos livros têm o prazo máximo amanhã?".

O que se perde: Ocupa um pouco mais de espaço do que só armazenar um dado inteiro relativo com o dia de empréstimo.

D5 — Quantidade de exemplares disponíveis de um título

Decisão: ARMAZENAR.

Justificativa: Essa é a pegadinha, o cálculo de quantidade de exemplares disponíveis é feita constantemente sempre que um leitor deseja consultar um livro. Por se tratar de uma consulta constante, se fosse calculada, poderia causar lentidão no banco de dados, por fazer muitas operações COUNT.

O que se perde: Velocidade na exibição de busca no catálogo.

D6 — Quantidade total de exemplares de um título

Decisão: CALCULAR NA CONSULTA.

Justificativa: É um valor derivado diretamente de exemplar, sempre que exemplares forem atualizados ele também terá que ser mudado, enquanto um simples COUNT consegue esse resultado.

O que se perde: Velocidade na exibição de quantidade de exemplares para cada livro.

D7 — Idade do leitor

Decisão: CALCULAR NA CONSULTA.

Justificativa: Idade sempre é armazenada por data e calculada, pois, senão, terá que ser atualizada todo dia.

O que se perde: Poder de processamento para realizar essa operação.

D8 — Data de nascimento do leitor

Decisão: ARMAZENAR.

Justificativa: É um atributo estático do mundo real. 

O que se perde: Necessários cálculos rígidos para saber a idade, pois, se errar, pode-se falar que é maior de idade quem não é.

D9 — Se o leitor está bloqueado por multa (R3)

Decisão: CALCULAR NA CONSULTA.

Justificativa: O status de bloqueio é uma condição lógica de negócio verificada pelo cálculo de valor de multa ser maior do que 15.00.

O que se perde: Velocidade para autorizar um novo empréstimo.

D10 — Categoria do leitor

Decisão: ARMAZENAR.

Justificativa: É um atributo cadastral da entidade leitor que define as regras de condição.

O que se perde: Flexibilidade. Uma pessoa não pode fazer parte de duas categorias, mas e se o bibliotecário também for aluno? 

D11 — Total de empréstimos do leitor no histórico

Decisão: CALCULAR NA CONSULTA. 

Justificativa: Um banco de dados nunca apaga dados registrados no histórico, então o melhor é salvar o histórico de registro e, com um cálculo indexado com o id do leitor, será bem rápido e eficiente.

O que se perde: Desempenho por utilizar poder de processamento.

D12 — O título mais emprestado do mês passado

Decisão: CALCULAR NA CONSULTA.

Justificativa: É uma métrica analítica de relatório baseada em registros de empréstimos ocorridos durante o mês anterior.

O que se perde: Rapidez na geração de dashboard com os livros mais emprestados.