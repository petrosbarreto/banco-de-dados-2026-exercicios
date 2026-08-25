# Projeto Integrador — **Acervo**: a base de dados do sistema de biblioteca

**Unidade Curricular:** Banco de Dados — UNIFG 2026/2
**Formato:** equipes de 3 a 4 · 7 marcos · entregue por pull request

---

## O que se constrói

A base de dados do [`sistema-biblioteca-qa`](https://github.com/petrosbarreto/sistema-biblioteca-qa)
— a aplicação de empréstimo de livros que a mesma turma audita em **Garantia da
Qualidade de Software**.

Esta UC não pede um segundo sistema. Pede a **camada de dados** daquele: modelada,
normalizada, com integridade declarada no banco, transações corretas sob
concorrência, plano de recuperação testado e política de acesso escrita.

```
      QUALIDADE DE SOFTWARE            BANCO DE DADOS
      audita o sistema                 constroi a base de dados
              │                                 │
              └────────────┬────────────────────┘
                           ▼
              o mesmo sistema-biblioteca-qa

      o trabalho final da A3 desta UC e o capitulo de dados
      do relatorio de auditoria da outra
```

---

## O domínio: a Biblioteca Municipal

Os números abaixo são fixos e valem para todos os marcos e para todas as aulas.
Modelagem sem volumetria produz decisão sem critério — um índice que não se justifica
em 200 registros se justifica em 31 mil.

```
  4 UNIDADES              sede no centro + tres bairros
                          o exemplar pertence a uma unidade
                          o leitor pode retirar em qualquer uma

  18.400 TITULOS          livro, periodico, midia (DVD, audiolivro)
                          ISBN quando existe; periodico nao tem

  31.200 EXEMPLARES       copias fisicas do titulo
                          cada uma com codigo, estado e localizacao

  9.700 LEITORES ATIVOS   com endereco, contato e historico
                          categorias: comum, estudante, professor, infantil

  380 EMPRESTIMOS/DIA     media; pico de 1.100 na volta as aulas
                          prazo varia por categoria de leitor e tipo de titulo

  ~6% DE ATRASO           gera multa por dia, com teto
                          multa suspende novo emprestimo acima de um limite

  22 FUNCIONARIOS         atendimento, acervo, administracao
                          papeis diferentes veem dados diferentes
```

### As regras de negócio que a base precisa sustentar

| # | Regra | Consequência para o modelo |
|---|---|---|
| R1 | Um exemplar só pode estar emprestado a um leitor por vez | restrição que o banco precisa garantir, não a aplicação |
| R2 | O prazo depende da categoria do leitor **e** do tipo de título | o prazo não é constante nem atributo do empréstimo |
| R3 | Leitor com multa acima do limite não retira novo exemplar | regra que envolve soma de outra tabela |
| R4 | Reserva vira empréstimo quando o exemplar é devolvido | duas entidades com transição de estado entre elas |
| R5 | Periódico não tem ISBN; livro tem, e é único | atributo obrigatório para um subtipo e ausente em outro |
| R6 | O histórico de empréstimo nunca é apagado | exclusão de leitor não pode cascatear |
| R7 | Exemplar danificado sai de circulação sem sair do acervo | estado, não exclusão |
| R8 | O mesmo título pode ter exemplares em unidades diferentes | onde a chave composta aparece |

⚠️ **A R1 é a regra que separa modelagem boa de modelagem ingênua.** "A aplicação
verifica antes de emprestar" não é resposta: duas requisições simultâneas passam
pela verificação antes de qualquer uma gravar. A UA 5 volta a isso, e o B4 exige a
demonstração.

### O que o sistema já tem, e o que está errado nele

O `sistema-biblioteca-qa` vem com um esquema **em uso e com defeitos**. Alguns são
erros de implementação; outros são decisões que funcionam hoje e cobram depois.

Encontrá-los não é palpite: é prova. Uma anomalia de normalização se demonstra
exibindo a dependência funcional que a viola e o `UPDATE` que produz inconsistência.
Uma chave estrangeira ausente se demonstra inserindo o registro órfão que o banco
deveria ter recusado.

O **B3** é esse laudo, e cada anomalia provada nele é um defeito registrável na
auditoria da outra UC.

---

## Os sete marcos

Cada marco é um pull request no repositório de exercícios, título
`[Projeto BN] Nome da Equipe`, dentro de `projeto/<nome-da-equipe>/`.

### B1 — Modelo conceitual e dicionário de dados · aula 12 · 15%

| Artefato | Conteúdo |
|---|---|
| DER completo | entidades, atributos, identificadores, relacionamentos com cardinalidade e participação |
| Dicionário de dados | por atributo: nome, tipo, domínio, obrigatoriedade, regra, exemplo |
| Decisões de modelagem | as escolhas em que havia mais de uma alternativa defensável, com a razão |
| Rastreamento das regras | tabela R1–R8 → onde cada regra aparece no modelo |
| Consultas previstas | dez perguntas que a base precisará responder, em linguagem natural |

As **consultas previstas** existem para um propósito específico: modelo se avalia
pelo que ele permite perguntar. Uma estrutura elegante que não responde "quantos
exemplares deste título estão disponíveis na unidade X agora" é uma estrutura errada.

⚠️ **Ao menos três decisões de modelagem precisam declarar a alternativa recusada.**
Entidade ou atributo, entidade associativa ou dois relacionamentos, generalização ou
tabela única com campo de tipo. Modelo sem alternativa declarada não passa de metade
no critério de justificativa.

### B2 — Modelo lógico, físico e SQL · aula 20 · 20%

| Artefato | Conteúdo |
|---|---|
| Modelo lógico | tabelas, colunas, chaves primárias e estrangeiras, derivadas do DER |
| DDL executável | script que cria o esquema inteiro do zero, sem erro, com restrições |
| Carga de dados | volume realista: ao menos 5 000 exemplares e 2 000 leitores, gerados |
| 20 consultas | escritas, executadas, com o resultado e o que cada uma responde |
| Justificativa de tipos | por que `numeric` e não `float` para multa, por que `date` e não `timestamp` |

As 20 consultas precisam cobrir: filtro, ordenação, tratamento de nulo, os quatro
tipos de junção, autojunção, agregação com `GROUP BY` e `HAVING`, subconsulta,
consulta correlacionada, CTE e ao menos uma função de janela.

⚠️ **O DDL é executado na correção.** `psql -f esquema.sql` em banco vazio precisa
terminar sem erro. Script que depende de estado prévio, ou que só roda na máquina de
quem escreveu, não vale nota.

### B3 — Normalização e laudo de anomalias · aula 25 · 15%

| Artefato | Conteúdo |
|---|---|
| Análise de dependências funcionais | por tabela do **próprio** esquema da equipe |
| Prova de forma normal | em que forma cada tabela está, e a demonstração |
| Laudo do esquema do sistema | as anomalias do `sistema-biblioteca-qa`, cada uma **provada** |
| Correção proposta | o esquema normalizado, com o que a correção custa |
| Decisão de desnormalização | se houver, com a razão e o risco assumido |

Cada anomalia do laudo segue este formato:

```
ANOMALIA        qual e (insercao, atualizacao ou exclusao)
TABELA          onde
DEPENDENCIA     a dependencia funcional que viola a forma normal
PROVA           o comando que produz a inconsistencia, e o resultado
IMPACTO         o que isso causa na operacao da biblioteca
CORRECAO        o esquema corrigido
CUSTO           o que a correcao exige - migracao, mudanca na aplicacao
```

⚠️ **Anomalia sem prova executável não conta.** E anomalia inventada zera o marco —
o valor de um laudo é inteiramente a confiança em quem o escreveu.

**Desnormalizar é uma decisão legítima.** Uma coluna redundante que evita uma junção
em consulta de painel pode valer a pena. O que não se aceita é desnormalização por
descuido: se está lá de propósito, está escrito, com o risco de inconsistência
declarado e o mecanismo que o controla.

### B4 — Transações e concorrência · aula 30 · 15%

| Artefato | Conteúdo |
|---|---|
| Transações do sistema | quais operações são transação, e por que o limite é ali |
| Demonstração das anomalias | leitura suja, leitura não repetível, leitura fantasma, atualização perdida |
| Nível de isolamento escolhido | por operação, com a justificativa e o custo |
| A R1 sob concorrência | a prova de que dois empréstimos simultâneos do mesmo exemplar não passam |
| Impasse provocado e resolvido | o cenário, a detecção, e o que a aplicação faz ao receber o erro |

A demonstração é feita em **duas sessões `psql` simultâneas**, com a sequência de
comandos e a saída de cada uma registradas em ordem. Descrição não substitui a saída.

⚠️ **O item central é a R1.** "Um exemplar emprestado a um leitor por vez" precisa
ser garantido de forma que duas requisições simultâneas não consigam violar. Há mais
de uma solução correta — restrição de unicidade parcial, `SELECT ... FOR UPDATE`,
isolamento serializável com repetição — e a equipe escolhe uma e prova que funciona.

Prova aqui significa: as duas sessões executam, uma falha, e a saída mostra qual e
por quê.

### B5 — Recuperação · aula 34 · 10%

| Artefato | Conteúdo |
|---|---|
| Estratégia de backup | o quê, com que frequência, retido por quanto tempo, onde |
| RPO e RTO declarados | quanto dado a biblioteca aceita perder, e em quanto tempo volta |
| Procedimento de restauração | passo a passo, executável por quem não escreveu |
| **Teste do plano** | a restauração executada de verdade, com a evidência |
| Cenários de falha | perda de disco, exclusão acidental, corrupção, erro de aplicação |

⚠️ **Plano de recuperação não testado não vale nota.** É o critério mais rígido do
projeto, e a razão é que um plano não testado é indistinguível de um plano que não
funciona — a diferença só aparece no dia em que ele é necessário.

O teste exige: destruir uma cópia da base, restaurar, e provar que o dado voltou.
A evidência é a saída dos comandos, incluindo a contagem antes e depois.

### B6 — Componente NoSQL · aula 37 · 10%

| Artefato | Conteúdo |
|---|---|
| O problema escolhido | qual necessidade da biblioteca o relacional atende mal |
| O modelo NoSQL adequado | documento, chave-valor, coluna ou grafo, com a razão |
| Implementação mínima | funcionando, com dado real do domínio |
| O que se ganha | medido, não afirmado |
| **O que se perde** | consistência, junção, restrição declarada, ferramenta, pessoal |
| A decisão final | usar ou não usar, e por quê |

⚠️ **"Não usar NoSQL" é uma resposta válida e pode tirar nota cheia** — desde que a
análise tenha sido feita e a conclusão esteja fundamentada. O que não vale ponto é
acrescentar um MongoDB ao projeto porque NoSQL é moderno.

Problemas da biblioteca em que a discussão é genuína: catálogo de busca textual;
histórico de navegação para recomendação; contagem de disponibilidade em tempo real;
grafo de "quem leu isto também leu aquilo".

### B7 — Administração, segurança e desempenho · aula 40 · 15% · **trabalho final da A3**

| Artefato | Conteúdo |
|---|---|
| Papéis e privilégios | os 22 funcionários em papéis, com o que cada papel acessa |
| Política de acesso em SQL | `CREATE ROLE`, `GRANT`, `REVOKE`, executáveis |
| Dado pessoal e LGPD | o que é dado pessoal na base, base legal, retenção, minimização |
| Auditoria | o que se registra, onde, por quanto tempo, e quem pode ler o registro |
| Diagnóstico de desempenho | três consultas lentas, com `EXPLAIN ANALYZE` antes e depois |
| Índices | quais existem, por que cada um, e o que cada um custa em escrita |
| **Capítulo de dados da auditoria** | consolidação para o relatório de Qualidade de Software |

O último item é o que faz deste marco o **trabalho final da A3**: ele é escrito para
entrar no relatório de auditoria da outra UC, com a linguagem e a estrutura daquele
documento.

---

## O capítulo de dados do relatório de auditoria

O que se entrega à outra UC não é o projeto inteiro: é a leitura dele em chave de
qualidade.

```
1  RESUMO           o que e a base de dados, em uma pagina
2  ACHADOS          as anomalias e defeitos encontrados no esquema do
                    sistema, com prova de reproducao e severidade
3  CORRECOES        o que foi corrigido, e como se verifica
4  RISCOS ACEITOS   o que nao foi corrigido, e por que
5  METRICAS         numeros da base: consultas lentas, indices, tamanho,
                    tempo de restauracao, cobertura de restricao
6  RISCO RESIDUAL   o que permanece exposto
```

### A métrica que ninguém pensa em medir

**Cobertura de restrição.** Quantas das regras de negócio R1–R8 estão garantidas
**pelo banco**, e quantas dependem de a aplicação lembrar de verificar.

```
regras garantidas pelo banco
────────────────────────────  x 100
     total de regras
```

É a métrica mais reveladora do projeto. Regra que depende da aplicação sobrevive até
a primeira rotina de importação, o primeiro script de correção manual, o primeiro
desenvolvedor novo que não conhecia a regra.

---

## Rubrica de cada marco

| Critério | Pontos | O que se avalia |
|---|---|---|
| **Corretude técnica** | 35 | o SQL roda, as consultas respondem, as provas se reproduzem |
| **Justificativa das decisões** | 30 | cada escolha tem razão, **com a alternativa recusada e o custo** |
| **Qualidade dos artefatos** | 25 | modelo legível, dicionário completo, script organizado |
| **Clareza da comunicação escrita** | 10 | o texto é entendível por quem não fez o trabalho |

### Sobre o critério de justificativa

Na faixa mais alta, a justificativa faz quatro coisas:

```
1  liga a escolha a uma regra de negocio ou a volumetria do dominio
2  declara o que a escolha CUSTA - escrita mais lenta, consulta mais
   complexa, migracao futura, espaco
3  menciona a alternativa considerada e por que foi recusada
4  reconhece o que fica exposto apesar da escolha
```

Três linhas que fazem as quatro coisas valem mais que três páginas descrevendo o que
foi feito.

---

## Regras de entrega

| Regra | Detalhe |
|---|---|
| Formato | SQL em arquivo `.sql`, texto em Markdown, diagramas em PNG ou SVG |
| Título do PR | `[Projeto BN] Nome da Equipe` |
| Prazo | véspera da aula do marco, 23h59 |
| Atraso | até 7 dias, −20 pontos; acima disso, marco não entregue |
| Execução | todo script é executado na correção, em banco vazio |

### Regras não negociáveis

**Nenhum dado pessoal real.** Os 9 700 leitores são gerados. Nome, CPF, endereço,
telefone e e-mail são fictícios — inclusive os seus. A UC trata de LGPD na aula 38, e
seria estranho violá-la no próprio projeto.

**Nenhuma credencial versionada.** Senha de banco, arquivo `.pgpass`, `.env`,
`docker-compose` com senha real. O CI bloqueia o pull request, e remover depois não
resolve: o histórico do Git preserva o conteúdo.

**Nenhum dado de terceiro sem direito de uso.** Se a equipe importar catálogo de
biblioteca real para popular a base, precisa declarar a origem e o direito de uso. O
plano de ensino desta UC pede respeito à propriedade intelectual ao usar dados de
terceiros, e essa é a aplicação concreta disso.

**Todo artefato é executável.** DDL que não roda, consulta que não retorna, prova que
não se reproduz e plano que não foi testado valem zero no critério de corretude —
independentemente da qualidade do texto ao redor.

**Achado inventado zera o marco.** Vale para as anomalias do B3 e para os números do
B7. É a falta mais grave possível aqui, porque o valor de um laudo é a confiança em
quem o assina.
