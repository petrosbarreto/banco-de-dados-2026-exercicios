# 🗄️ Exercícios — Banco de Dados

**UNIFG 2026/2** · Prof. Petros Barreto · nível intermediário
**160h** — 40 aulas de 4h · 8 Unidades de Aprendizagem

Repositório **público** da UC. Aqui ficam as listas semanais, a especificação do
projeto **Acervo** e a validação automática dos pull requests.

> Os **slides** ficam em repositório separado. O link é distribuído em sala e no
> ambiente virtual.

---

## 🔗 Esta UC é integrada a Garantia da Qualidade de Software

A mesma turma cursa as duas, sobre o **mesmo sistema** — o
[`sistema-biblioteca-qa`](https://github.com/petrosbarreto/sistema-biblioteca-qa).

```
BANCO DE DADOS   modela, implementa e administra a base de dados
QUALIDADE        audita o sistema, incluindo a camada de dados

o trabalho final da A3 desta UC (marco B7) e o capitulo de dados
do relatorio de auditoria da outra
```

O sistema tem **defeitos plantados, e alguns são de banco de dados**. Encontrá-los e
**prová-los** é o marco B3, e cada anomalia provada aqui é um defeito registrável na
auditoria da outra UC.

---

## 🚀 Começando (uma vez no semestre)

```bash
# 1. Faca FORK deste repositorio

# 2. Clone o SEU fork
git clone https://github.com/SEU-USUARIO/banco-de-dados-2026-exercicios.git
cd banco-de-dados-2026-exercicios

# 3. Aponte para o original, para receber as listas novas
git remote add upstream \
  https://github.com/petrosbarreto/banco-de-dados-2026-exercicios.git
```

### As duas ferramentas do semestre

```
aulas 01-05    SQLite + DB Browser for SQLite      ver o banco
aulas 06-40    PostgreSQL 17                       trabalhar com o banco
```

**Aulas 01 a 05 — DB Browser for SQLite.** Baixe em <https://sqlitebrowser.org>. O
banco é um arquivo: sem servidor, sem senha, sem configuração. A estrutura fica
visível na tela enquanto os conceitos estão sendo construídos.

⚠️ **Ligue a verificação de chave estrangeira** em *Editar → Preferências → Banco de
dados*. O SQLite vem com ela desligada por padrão, e sem isso o banco aceita dado
inconsistente em silêncio.

**Da aula 06 em diante — PostgreSQL 17.** É o SGBD do projeto Acervo e de todos os
marcos.

```bash
docker run --name acervo -e POSTGRES_PASSWORD=devlocal -p 5432:5432 -d postgres:17
docker exec -it acervo psql -U postgres -c "SELECT version();"
```

### Antes de cada lista nova, atualize seu fork

```bash
git switch main && git pull upstream main && git push origin main
```

---

## 📤 Entregando uma lista

```bash
git switch main && git pull upstream main
git switch -c aula14

# resolva dentro de exercicios/aula14/
# CONFIRA antes de enviar: o script roda em banco vazio?
docker exec -i acervo psql -U postgres -d teste_limpo < exercicios/aula14/esquema.sql

git add exercicios/aula14
git commit -m "Aula 14: juncoes e o efeito do LEFT JOIN"
git push -u origin aula14

# abra o Pull Request com o titulo EXATO:
#   [Aula 14] Seu Nome Completo
```

⚠️ **PR com título fora do padrão não é corrigido.** O formato é
`[Aula NN] Nome Completo`. Para o projeto: `[Projeto B3] Nome da Equipe`.

### 🤖 Validação automática

| Verificação | Se falhar |
|---|---|
| Presença de `RESPOSTAS.md` na pasta alterada | ❌ comentário pedindo o arquivo |
| Todo `.sql` da pasta **executa** em banco limpo | ❌ comentário com o erro do banco |
| Título do PR no padrão | ⚠️ aviso |
| **Credencial versionada** | ❌ **bloqueia o PR** |
| Arquivo `.db` ou `.sqlite` versionado | ❌ **bloqueia o PR** |
| Arquivo acima de 25 MB | ❌ **bloqueia o PR** |

O CI executa os seus scripts de verdade, na mesma ferramenta da aula:

| Pasta | Onde o CI executa |
|---|---|
| `exercicios/aula01` a `aula05` | **SQLite**, com `PRAGMA foreign_keys = ON` |
| `exercicios/aula06` em diante, e `projeto/` | **PostgreSQL 17** |

Se o script depende de estado que só existe na sua máquina, o CI descobre — o que é
melhor que o corretor descobrir.

⚠️ **Não versione o arquivo `.db`.** O banco se reconstrói a partir dos seus scripts, e
é isso que se corrige. Um `.db` no repositório é entrega que não se consegue conferir —
e o CI bloqueia.

---

## 🔴 Quatro regras que zeram a entrega

**Nenhum dado pessoal real.** Os leitores são gerados. Nome, CPF, endereço, telefone
e e-mail são fictícios — inclusive os seus. A UC trata de LGPD na aula 38, e seria
estranho violá-la no próprio projeto.

**Nenhuma credencial versionada.** Senha de banco, `.pgpass`, `.env`,
`docker-compose` com senha real. O CI bloqueia o PR — e remover depois **não
resolve**: o histórico do Git preserva o conteúdo, e este repositório é público. A
correção é trocar a senha, tratando-a como comprometida.

**Nenhum dado de terceiro sem direito de uso.** Se você importar catálogo de
biblioteca real para popular a base, declare a origem e o direito de uso. O plano de
ensino pede respeito à propriedade intelectual ao usar dados de terceiros.

**Nenhum achado inventado.** Vale para as anomalias do B3 e para os números do B7.
Anomalia sem prova executável não conta; anomalia fabricada zera o marco. O valor de
um laudo é inteiramente a confiança em quem o assina.

---

## 📂 Estrutura de cada entrega

```
exercicios/aulaNN/
├── RESPOSTAS.md          # respostas escritas, saidas de comando, analises
├── 01-esquema.sql        # DDL, quando a lista pedir
├── 02-carga.sql          # dados de teste, quando necessario
├── 03-consultas.sql      # DQL, uma consulta por bloco, comentada
├── capturas/             # capturas de tela, quando a lista pedir
└── diagramas/            # DER em PNG ou SVG
```

Os `.sql` são **numerados** porque o CI os executa em ordem alfabética. Se a ordem
importa — e ela importa: esquema antes de carga, carga antes de consulta — o número é
o que a garante.

**Regras não negociáveis:**

1. `RESPOSTAS.md` com as seções nomeadas **como no enunciado** (`## Parte A`, `### A1`).
2. **Saída de comando é copiada, não descrita.** "Deu erro de chave estrangeira" não
   é evidência; o bloco com a mensagem completa é.
3. Todo `.sql` roda em **banco vazio**, do começo ao fim, sem erro. Comando que
   *deve* falhar — como os erros de restrição provocados de propósito — vai no
   `RESPOSTAS.md`, nunca em um `.sql`.
4. Consulta entregue vem com o resultado que ela produziu.
5. Diagrama legível na tela. Texto pequeno demais conta como ausente.

---

## 📊 Rubrica padrão de todas as listas

| Critério | Pontos | O que se avalia |
|---|---|---|
| **Corretude técnica** | 35 | o SQL roda e responde o que foi pedido |
| **Justificativa das decisões** | 30 | cada escolha tem razão, com o custo declarado |
| **Qualidade dos artefatos** | 25 | modelo legível, dicionário completo, script organizado |
| **Clareza da comunicação escrita** | 10 | entendível por quem não fez o trabalho |

### Prazos

| | |
|---|---|
| Entrega | até a **véspera** da aula seguinte, 23h59 |
| Atraso de até 7 dias | −20 pontos |
| Atraso acima de 7 dias | não corrigido (conta como descartada) |

A nota de listas é a média das entregas, **descartando as duas piores**.

---

## 🧮 Composição da nota

| Instrumento | Peso |
|---|---|
| Exercícios semanais — 40 listas | 30% |
| Marcos do projeto Acervo — B1 a B6 | 45% |
| Participação em revisões entre equipes | 5% |
| **Trabalho final da A3** — B7, integrado a Qualidade de Software | 20% |

---

## 🛠️ Projeto Integrador: **Acervo**

A base de dados do sistema de biblioteca. Especificação completa em
[`projeto/README.md`](projeto/README.md).

```
BIBLIOTECA MUNICIPAL

  4 unidades · 18.400 titulos · 31.200 exemplares
  9.700 leitores ativos · 380 emprestimos/dia · 22 funcionarios
```

| Marco | Aula | Entrega | Peso |
|---|---|---|---|
| B1 | 12 | modelo conceitual (DER) e dicionário de dados | 15% |
| B2 | 20 | modelo lógico e físico, DDL executável, carga e 20 consultas | 20% |
| B3 | 25 | normalização até BCNF e o laudo de anomalias do sistema | 15% |
| B4 | 30 | transações, isolamento e anomalias de concorrência reproduzidas | 15% |
| B5 | 34 | plano de backup e recuperação, com **teste** de restauração | 10% |
| B6 | 37 | componente NoSQL justificado | 10% |
| B7 | 40 | administração, segurança, desempenho e apresentação | 15% |

⚠️ **Plano de recuperação não testado não vale nota.** É o critério mais rígido do
projeto: um plano não testado é indistinguível de um plano que não funciona, e a
diferença só aparece no dia em que ele é necessário.

---

## 📚 Índice das listas

| UA | Aulas | Tema |
|---|---|---|
| **1** | [01](exercicios/aula01) · 02 · 03 · 04 · 05 | fundamentos, arquitetura de SGBD, modelo relacional, o domínio |
| **2** | 06 · 07 · 08 · 09 · 10 · 11 · 12 | modelagem conceitual, lógica e física |
| **3** | 13 · 14 · 15 · 16 · 17 · 18 · 19 · 20 | DDL, DML, DQL, junções, agregação, subconsulta, índices, DCL/TCL |
| **4** | 21 · 22 · 23 · 24 · 25 | dependência funcional, formas normais, BCNF, integridade referencial |
| **5** | 26 · 27 · 28 · 29 · 30 | ACID, isolamento, bloqueios, MVCC |
| **6** | 31 · 32 · 33 · 34 | recuperação, backup, restauração, PITR |
| **7** | 35 · 36 · 37 | NoSQL, os quatro modelos, Big Data |
| **8** | 38 · 39 · 40 | administração e LGPD, desempenho, apresentação |

As listas são publicadas **na semana da aula correspondente**.

---

## 🧰 Ferramentas

| Ferramenta | Onde obter |
|---|---|
| **DB Browser for SQLite** (aulas 01–05) | <https://sqlitebrowser.org> |
| PostgreSQL 17 (aula 06 em diante) | <https://www.postgresql.org/download/> ou via Docker |
| DBeaver | <https://dbeaver.io/download/> |
| pgAdmin | <https://www.pgadmin.org/download/> |
| MongoDB Community | <https://www.mongodb.com/try/download/community> |
| dbdiagram.io | <https://dbdiagram.io> |
| draw.io | <https://app.diagrams.net> |

---

## 📖 Bibliografia

**Básica:** ELMASRI & NAVATHE, *Sistemas de banco de dados*, 7. ed. · DATE,
*Introdução a sistemas de bancos de dados*, 8. ed. · SILBERSCHATZ, KORTH &
SUDARSHAN, *Sistema de banco de dados*, 6. ed.

**Complementar:** HEUSER, *Projeto de banco de dados*, 6. ed. · MACHADO, *Banco de
dados: projeto e implementação* · SADALAGE & FOWLER, *NoSQL Distilled* ·
KLEPPMANN, *Designing Data-Intensive Applications*.

---

## 🤝 Colaboração e integridade

✅ **Permitido:** discutir modelagem com colegas; consultar documentação e livros;
usar assistentes de IA **desde que** você declare o uso no `RESPOSTAS.md` e
**entenda** cada linha entregue.

❌ **Não permitido:** copiar entrega de outro aluno; entregar SQL que você não
executou; inventar resultado; commitar credencial.

> **Posso pedir que você explique qualquer consulta da sua entrega.** Não conseguir
> explicar zera o item — independentemente de onde ela veio.

Resultado de consulta fabricado é o caso mais grave, porque a UC inteira depende de
execução. Zera a entrega.

---

**Dúvidas?** Abra uma [Issue](../../issues) ou pergunte em sala.
