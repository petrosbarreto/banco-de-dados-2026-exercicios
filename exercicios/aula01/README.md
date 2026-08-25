# Exercício — Aula 01: Anomalias, Serviços do SGBD e o Primeiro Esquema

**Unidade Curricular:** Banco de Dados — UNIFG 2026/2
**Entrega:** até a véspera da Aula 02, 23h59 — PR `[Aula 01] Seu Nome Completo`

> ⚠️ **Saída de comando é copiada, não descrita.** E todo `.sql` entregue é executado
> pelo CI em banco limpo. Nas aulas 01 a 05 a execução é em **SQLite**; da aula 06 em
> diante, em **PostgreSQL 17**.

**Ferramenta desta lista:** [DB Browser for SQLite](https://sqlitebrowser.org) — o
mesmo programa usado no laboratório da aula. O banco é um arquivo: sem servidor, sem
senha, sem configuração.

---

## Parte A — Anomalias de uma estrutura sem estrutura (25 pontos)

A tabela abaixo é o registro de empréstimos da Biblioteca Municipal antes de existir
banco de dados. Ela está em [`planilha.csv`](planilha.csv).

| codigo_exemplar | titulo | autor | isbn | leitor | telefone_leitor | categoria | data_emprestimo | data_devolucao |
|---|---|---|---|---|---|---|---|---|
| EX-00412 | Vidas Secas | Graciliano Ramos | 9788501000000 | Ana Souza | 81 99000-1122 | estudante | 2026-08-03 | 2026-08-17 |
| EX-01180 | Vidas Secas | Graciliano Ramos | 9788501000000 | Bruno Lima | 81 99000-3344 | comum | 2026-08-04 | 2026-08-18 |
| EX-00412 | Vidas Secas | GRACILIANO RAMOS | 9788501000000 | Ana Souza | 81 99000-1122 | estudante | 2026-08-20 | 2026-09-03 |
| EX-02901 | O Cortiço | Aluísio Azevedo | 9788501000017 | Ana Souza | 81 98888-7766 | estudante | 2026-08-05 | 2026-08-19 |
| EX-00733 | Grande Sertão: Veredas | João G. Rosa | 9788501000024 | Carla Dias | 81 99000-5566 | professor | 2026-08-06 | 2026-09-06 |
| EX-01180 | Vidas Secas | Graciliano Ramos | 9788501000000 | Ana Souza | 81 99000-1122 | estudante | 2026-08-04 | 2026-08-18 |
| EX-04120 | Memórias Póstumas | Machado de Assis | 9788501000031 | | | | | |

**A1 (15 pts).** Encontre **cinco** problemas nesta tabela. Para cada um:

```markdown
### Problema 1 — dois telefones para a mesma leitora

**Tipo:** anomalia de atualização
**Onde:** linhas 1, 3, 6 (81 99000-1122) e linha 4 (81 98888-7766)
**Por que a estrutura permite:** o telefone é atributo do empréstimo, e não do
leitor. Nada obriga as linhas do mesmo leitor a concordarem.
**Consequência na operação:** a biblioteca não sabe para qual número avisar sobre
atraso. Vai ligar para o errado em 1 de 4 tentativas.
**A prova:** (a consulta SQL que demonstra o problema, com o resultado)
```

Carregue a planilha em uma tabela única e **prove cada problema com uma consulta**.

No DB Browser, o caminho mais rápido é importar o CSV direto:

```
Arquivo  ->  Importar  ->  Tabela a partir de arquivo CSV
   escolha  planilha.csv
   marque  "Primeira linha contem nomes de coluna"
   nome da tabela:  emprestimos_planilha
```

Se preferir criar por SQL, o esquema é este — e note que **nenhuma coluna tem
restrição**, porque a planilha original também não tinha:

```sql
CREATE TABLE emprestimos_planilha (
  codigo_exemplar TEXT, titulo TEXT, autor TEXT, isbn TEXT,
  leitor TEXT, telefone_leitor TEXT, categoria TEXT,
  data_emprestimo DATE, data_devolucao DATE
);
-- carregue os dados e escreva as consultas que expoem cada problema
```

⚠️ **Se você importou o CSV, confira as células da última linha.** Os campos vazios do
"Memórias Póstumas" podem ter entrado como texto vazio em vez de `NULL`, dependendo da
opção de importação. A diferença muda o resultado das suas consultas — e perceber isso
já é metade do exercício A2.

⚠️ **Problema apontado sem consulta que o prove vale metade.** A UC trabalha com
prova executável desde a primeira lista.

**A2 (10 pts).** A linha 7 — "Memórias Póstumas", com todos os campos de empréstimo
vazios — é a anomalia de inserção em ação: o título existe no acervo e não foi
emprestado a ninguém.

Responda:

1. Que problema essa linha causa na consulta "quantos empréstimos foram feitos em
   agosto"? Escreva a consulta e mostre o resultado com e sem a linha.
2. Que problema ela causa na consulta "qual a média de empréstimos por leitor"?
3. Qual das duas é mais perigosa, e por quê? (Dica: pense em qual delas alguém
   perceberia que está errada.)

---

## Parte B — Os seis serviços do SGBD (20 pontos)

Para **cada** um dos seis serviços vistos na aula, descreva um cenário concreto da
Biblioteca Municipal em que a **ausência** dele causa prejuízo. Um cenário por
serviço, com estas três partes:

```markdown
### 3 — Integridade

**O cenário:** a rotina noturna importa 400 registros de empréstimo de uma
biblioteca parceira. O arquivo vem com o código de um exemplar que não existe no
acervo.

**Sem o serviço:** os 400 registros entram. A partir de amanhã, o relatório de
exemplares emprestados soma um exemplar fantasma, e ninguém consegue devolvê-lo
porque ele não existe.

**Com o serviço:** a chave estrangeira recusa a linha, a importação falha com
mensagem, e o arquivo é corrigido antes de entrar.
```

⚠️ **Os cenários precisam ser diferentes entre si.** Seis variações de "o dado ficou
errado" valem um terço dos pontos. Cada serviço resolve um problema distinto, e o
exercício é justamente perceber qual.

**B7 (parte escrita).** Qual dos seis serviços você considera o mais fácil de
substituir por código na aplicação? E qual é **impossível** de substituir? Justifique
os dois.

---

## Parte C — Laboratório: o primeiro esquema (35 pontos)

Refaça o laboratório da aula por conta própria, em um banco **novo** — não reaproveite
o `acervo.db` feito em sala. Repetir do zero é o exercício.

**C0 (2 pts) — A integridade ligada.** Antes de tudo, ligue a verificação de chave
estrangeira e registre como você fez:

```
Editar -> Preferencias -> Banco de dados -> marcar "Chaves estrangeiras"
```

ou, na aba **Executar SQL**:

```sql
PRAGMA foreign_keys = ON;
SELECT * FROM pragma_foreign_keys();   -- deve retornar 1
```

⚠️ **Sem isso, dois dos quatro erros do C3 não acontecem** e o banco aceita dado
inconsistente em silêncio. Registre também: por que você acha que o SQLite vem com
essa verificação desligada por padrão? (Não há resposta única; o que se avalia é o
argumento.)

**C1 (7 pts) — O esquema.** Crie `01-esquema.sql` com as quatro tabelas da seção 8 da
aula: `titulo`, `exemplar`, `leitor`, `emprestimo`. Digite, não copie.

O script precisa rodar em banco **vazio**, do começo ao fim, sem erro. O CI confere,
executando em SQLite limpo.

**C2 (4 pts) — A carga.** Crie `02-carga.sql` com os dados da aula, incluindo o quarto
leitor sem nenhum empréstimo.

Depois, na aba **Procurar dados**, tire uma captura de tela da tabela `emprestimo` em
que se veja a coluna `data_devolucao` com as células `NULL`. Salve em
`capturas/nulos.png`.

**C3 (14 pts) — Os quatro erros.** Provoque cada um e registre:

| # | O comando | Pts |
|---|---|---|
| E1 | inserir exemplar de um título que não existe | 3 |
| E2 | inserir ISBN repetido | 3 |
| E3 | inserir empréstimo sem leitor | 3 |
| E4 | apagar um título que tem exemplares | 5 |

Para cada um: o comando, a **mensagem completa** que o DB Browser mostrou, qual
restrição impediu, e **qual anomalia da Parte A essa restrição está prevenindo**.

A última coluna é o que se avalia. A mensagem de erro se copia; a ligação entre a
restrição e a anomalia exige entender as duas.

⚠️ **Os comandos de erro ficam no `RESPOSTAS.md`, não nos arquivos `.sql`.** Os `.sql`
entregues precisam executar sem erro — se você colocar o E1 dentro do `01-esquema.sql`,
o CI reprova a entrega, corretamente.

**C4 (8 pts) — As consultas.** Crie `03-consultas.sql` com:

1. quantos exemplares de cada título estão emprestados agora;
2. a mesma pergunta por leitor, com `LEFT JOIN`;
3. a mesma pergunta por leitor, com `JOIN`;
4. a média de empréstimos por leitor, calculada dos dois jeitos.

Cole os resultados e explique a diferença entre as duas médias. Diga qual das duas
você apresentaria à direção da biblioteca, e por quê.

---

## Parte D — Guardar ou calcular (20 pontos)

Para cada atributo, decida: **armazenar** ou **calcular na consulta**? Justifique, e
declare **o que se perde** com a sua escolha.

| # | Atributo | Pts |
|---|---|---|
| D1 | dias de atraso de um empréstimo | 2 |
| D2 | valor da multa devida hoje | 2 |
| D3 | valor da multa efetivamente cobrada em 12/08 | 2 |
| D4 | data prevista de devolução | 2 |
| D5 | quantidade de exemplares disponíveis de um título | 2 |
| D6 | quantidade total de exemplares de um título | 1 |
| D7 | idade do leitor | 1 |
| D8 | data de nascimento do leitor | 1 |
| D9 | se o leitor está bloqueado por multa (R3) | 2 |
| D10 | categoria do leitor | 1 |
| D11 | total de empréstimos do leitor no histórico | 2 |
| D12 | o título mais emprestado do mês passado | 2 |

Formato de cada resposta:

```markdown
**D3 — valor da multa cobrada em 12/08: ARMAZENAR**

É um fato histórico, não uma derivação. Se a biblioteca mudar o valor diário da
multa no ano que vem, recalcular o passado produziria um número que nunca foi
cobrado de ninguém.

**O que se perde:** o valor pode divergir da regra vigente, e alguém vai perguntar
por que o cálculo não fecha. A resposta precisa estar documentada.
```

⚠️ **Resposta sem "o que se perde" vale metade dos pontos do item.**

Duas dessas doze são armadilhas — a resposta óbvia está errada. Encontrar quais e
explicar por quê vale **+4 de bônus**.

---

## Entrega

```
exercicios/aula01/
├── RESPOSTAS.md          # Partes A, B, C (analises) e D
├── 00-planilha.sql       # a tabela unica da Parte A, com a carga
├── 01-esquema.sql
├── 02-carga.sql
├── 03-consultas.sql
└── capturas/
    └── nulos.png         # a coluna data_devolucao com as celulas NULL
```

Os arquivos rodam em **ordem alfabética** no CI, em SQLite limpo. É por isso que eles
são numerados.

⚠️ **Não entregue o `acervo.db`.** O banco se reconstrói a partir dos seus scripts —
que é justamente o que o CI verifica. Arquivo `.db` no repositório é entrega que não se
consegue conferir.

---

## Rubrica

| Critério | Pontos |
|---|---|
| Corretude técnica — o SQL roda e responde o que foi pedido | 35 |
| Justificativa das decisões | 30 |
| Qualidade dos artefatos produzidos | 25 |
| Clareza da comunicação escrita | 10 |

**Prazo:** véspera da Aula 02, 23h59. Atraso de até 7 dias: −20 pontos. Acima disso,
não é corrigido.

---

## 🎁 Bônus (+10 pontos)

Na última etapa do laboratório da aula, o comando que viola a **R1** — o mesmo
exemplar emprestado a dois leitores ao mesmo tempo — **funciona**. Nenhuma restrição
do esquema o impede.

Proponha uma forma de impedir isso **no banco**, não na aplicação. Implemente **no
SQLite**, demonstre que o comando passa a falhar, e responda:

1. O que a sua solução impede a mais do que deveria? (Existe algum empréstimo
   legítimo que ela recusa?)
2. O que ela custa em escrita?
3. Ela funciona se dois atendentes gravarem no mesmo instante? Como você saberia?

*(A terceira pergunta é o assunto da aula 27. Não precisa resolver — argumente.)*

Não há uma única solução correta. Índice único parcial, coluna calculada e gatilho são
caminhos defensáveis no SQLite, e o que se avalia é a análise das três perguntas.

*(O PostgreSQL tem uma quarta opção, a restrição de exclusão sobre intervalos, que o
SQLite não oferece. Mencioná-la, mesmo sem implementar, conta a favor.)*
