# Automação Eternal Adventure

[![Testes](https://github.com/NicolasStudio/Automacao-Eternal-Adventure/actions/workflows/testes.yml/badge.svg)](https://github.com/NicolasStudio/Automacao-Eternal-Adventure/actions/workflows/testes.yml)

Testes automatizados de ponta a ponta do [Eternal Adventure](https://nicolasstudio.github.io/Eternal-Adventure/), um RPG de navegador. A automação usa **Robot Framework** com **SeleniumLibrary** e joga como um jogador de verdade: faz login, cria ou continua um personagem, confere o estado dele, cura a vida na enfermaria e enfrenta uma dungeon andar por andar.

## Tecnologias

- [Robot Framework](https://robotframework.org/) 7
- [SeleniumLibrary](https://github.com/robotframework/SeleniumLibrary) 6
- Python 3
- Google Chrome

## Como rodar

1. Instale as dependências:

   ```bash
   pip install robotframework robotframework-seleniumlibrary
   ```

2. Crie o arquivo de credenciais a partir do modelo e preencha com uma conta de teste do jogo:

   ```bash
   cp resources/variables/credenciais.example.robot resources/variables/credenciais.robot
   ```

   O `credenciais.robot` está no `.gitignore` e nunca vai para o repositório.

3. Rode todos os testes:

   ```bash
   robot -d results tests
   ```

   Para rodar só um arquivo, troque `tests` pelo caminho dele, por exemplo `tests/criar_novo_jogo.robot`. O relatório fica em `results/report.html`.

   Para rodar sem abrir a janela do Chrome, use `-v BROWSER:headlesschrome`.

### No GitHub Actions

A cada push na `main`, o workflow [`testes.yml`](.github/workflows/testes.yml) roda os testes rápidos com o Chrome sem janela: login, continuar o jogo, personagem, enfermaria, loja, venda e PVP. O relatório de cada execução fica disponível para download na aba **Actions**, como `relatorio`. Também dá para rodar manualmente pelo botão **Run workflow**.

Ficam de fora o `criar_novo_jogo.robot`, que sobrescreve o personagem, e o `dungeon.robot`, que é um loop longo. Esses rodam localmente.

O e-mail e a senha da conta de teste vêm dos secrets `EMAIL` e `PASSWORD` do repositório (**Settings → Secrets and variables → Actions**). O workflow monta o `credenciais.robot` com eles na hora de rodar.

## Estrutura

```
tests/                        casos de teste (um arquivo por funcionalidade)
resources/
  keywords/                   keywords reutilizáveis, agrupadas por tela
  variables/variables.robot   seletores e dados dos testes
  variables/credenciais.robot e-mail e senha da conta de teste (fora do git)
  libraries/itens.py          ajudante em Python que lê o tipo e a raridade do item pelo ícone
  settings/settings.robot     bibliotecas usadas
docs/imagens/                 prints usados neste README
```

Os casos de teste só chamam keywords com nomes legíveis, como `Criar novo jogo` e `Selecionar a classe    samurai`. Os seletores, as esperas e os cliques ficam dentro dos keywords.

Cada arquivo de teste abre o navegador no `Test Setup` e fecha no `Test Teardown`. Assim, cada caso começa com um navegador limpo, e o Chrome é fechado mesmo quando o teste falha. O Chrome abre sem som (`--mute-audio`), então a música do jogo não toca durante os testes.

## Decisões técnicas

- **Esperas pela tela, não por tempo.** O jogo é uma SPA: o painel de login, os modais e as telas são criados depois que a página carrega, e a tela de carregamento fica por cima interceptando os cliques. Os testes esperam o elemento certo aparecer (ou a tela de carregamento sumir) em vez de usar `Sleep`.
- **Seletores com escopo.** Alguns elementos existem duas vezes na página, um escondido e outro visível, como os campos de nome do login e da criação de personagem. Os seletores ficam presos ao modal ou à tela certa (`.continue-modal`, `#hud-screen`).
- **Menu que fecha ao clicar de novo.** No menu de baixo, clicar num item que já está aberto fecha a tela. O keyword `Abrir no menu do jogo` confere se a tela já está aberta antes de clicar.
- **Verificações sem print.** Para perguntar "esse elemento está aqui?", o SeleniumLibrary tira um print a cada falha, e uma rodada de dungeon gerava dezenas deles. O keyword `Status sem print` faz a pergunta com o print desligado.
- **Um personagem só, com progresso salvo.** Todos os testes continuam o mesmo personagem e salvam o jogo no fim, como um jogador de verdade. Por isso a ordem importa e os resultados mudam entre execuções (a dungeon pode ser vencida ou perdida). Os testes tratam os dois casos, e a dungeon termina como SKIP quando o personagem não tem nível para ela.
- **Credenciais fora do git.** O e-mail e a senha ficam no `credenciais.robot`, que está no `.gitignore`. No GitHub Actions, eles vêm dos secrets.

## Cenários

### Login

O teste abre o site, espera a tela de carregamento sumir e, se o modal de login aparecer, entra com a conta de teste.

![Tela de login](docs/imagens/01-login.png)

Se a conta já estiver aberta em outro navegador, o jogo mostra o aviso "Conta em uso". O teste desconecta a sessão anterior e segue.

### Tela inicial

Depois do login, o jogo abre a tela inicial. O botão **Continuar** só fica habilitado quando a conta já tem um personagem.

![Tela inicial com Novo Jogo e Continuar](docs/imagens/02-tela-inicial.png)

### Criar novo jogo

O teste clica em **Novo Jogo**. Se todos os espaços de personagem estiverem ocupados, ele confirma a troca. Depois disso:

1. gera um nome único (`Teste` + 3 números) e espera o jogo confirmar que o nome está livre;
2. escolhe a classe recebida como argumento: `Selecionar a classe    samurai`;
3. confere que o card ficou selecionado e clica em **Começar Aventura**.

![Seleção de classe com o Samurai escolhido](docs/imagens/04-selecao-de-classe.png)

As 10 classes ficam num dicionário em `variables.robot` (`warrior`, `archer`, `mage`, `barbarian`, `putrid`, `mimic`, `crazy`, `spark`, `samurai`, `singularity`).

Outro caso confere que o jogo **recusa um nome que já existe**: aparece o aviso "Esse nome já está sendo usado." e o botão Confirmar fica desabilitado.

### Continuar jogo

O teste clica em **Continuar** e escolhe um personagem da lista "Seus Personagens". O padrão é o slot 1.

![Lista de personagens do Continuar](docs/imagens/03-continuar-personagens.png)

### Dentro do jogo

Os dois fluxos, criar e continuar, terminam dentro do jogo. Se o modal de recompensa "Atualização" aparecer, o teste clica em **Coletar**. Depois confere a foto e o nome do personagem e os seis itens do menu de baixo: Personagem, Dungeons, Cidade, Fazenda, PVP e Cooperativo.

![Home do jogo com o menu de baixo](docs/imagens/05-home-do-jogo.png)

### Identificar o personagem

Antes de jogar, o teste precisa saber quem é o personagem. Ele abre a tela **Personagem** e lê:

- nível, ouro e vida (atual, máxima e porcentagem), na aba Status;
- o item de cada espaço de equipamento (arma, capacete, peitoral, calça, bota, anel e amuleto), na aba Equipados;
- quantos itens há em cada aba do inventário.

Tudo fica na variável `${PERSONAGEM}`, que os próximos passos consultam. Por exemplo: `${PERSONAGEM}[vida_percentual]` ou `${PERSONAGEM}[equipados][arma]`.

![Tela Personagem](docs/imagens/06-personagem.png)

### Enfermaria

Em **Cidade → Enfermaria**, o teste usa a **Recuperação Instantânea** ("Curar Agora"), que troca ouro por vida cheia. Ele confere três coisas: o aviso "Vida restaurada.", a vida cheia e o ouro descontado. O custo fica registrado no log. Se a vida já estiver cheia, não gasta nada.

![Enfermaria](docs/imagens/07-enfermaria.png)

### Dungeon

O teste entra na dungeon escolhida (por padrão a primeira, `bosque_1`, com 5 andares) e acompanha cada luta, que é automática:

1. **Antes de entrar:** identifica o personagem, **equipa os itens do inventário** e, se a vida estiver abaixo de **30%**, cura na enfermaria. O jogo não deixa começar uma dungeon com menos que isso.
2. **Fim de cada luta:** compara a barra de vida do jogador com a do monstro e registra quem venceu.
3. **Entre os andares:** fecha o modal de subir de nível, se aparecer. Depois abre o inventário pelo modal de vitória, equipa o que caiu e, se a vida estiver abaixo de 30%, usa as poções. Com vida suficiente, clica em **Continuar**. Sem poção, clica em **Sair**.
4. **Fim da dungeon:** venceu, saiu ou morreu, o teste cura na enfermaria se precisar e **salva o jogo**. Na derrota, antes disso, confere que o jogo saiu do combate e que a vida zerou.

Para equipar, o teste olha cada espaço vazio (arma, capacete, peitoral, calça, bota, anel e amuleto) e tenta os itens daquele tipo até um entrar. Os itens que o jogo recusa por nível ou classe ficam de lado.

![Combate na dungeon](docs/imagens/08-combate.png)

![Modal de vitória com os itens obtidos](docs/imagens/09-vitoria.png)

### Escolher a dungeon

Cada dungeon tem uma chave no dicionário `&{DUNGEONS}` de `variables.robot`, com o nível mínimo ao lado: de `bosque_1` (nível 1) até `inferno_chefe` (nível 90). A escolhida fica em `${DUNGEON_ESCOLHIDA}` e pode ser trocada na linha de comando, junto com o número de rodadas:

```bash
robot -d results -v DUNGEON_ESCOLHIDA:caverna_1 -v RODADAS_DUNGEON:5 tests/dungeon.robot
```

As dungeons ficam em várias páginas. O teste volta para a primeira e avança até achar o card. Antes de começar, compara o nível exigido pelo card com o nível do personagem. Sem nível suficiente, o teste termina como **SKIP** com o motivo:

```
Você não tem nível suficiente: a dungeon deserto_chefe (Boss) exige nível 50, personagem está no nível 2
```

### Pular a dungeon

Depois de concluir a mesma dungeon **3 vezes**, o jogo libera o botão **Pular**, que simula a dungeon inteira de uma vez. O keyword `Verificar se pode pular a dungeon` lê o selo do card (por exemplo "2/3") e confere se o botão está liberado. Se estiver, a rodada primeiro enche a vida na enfermaria, porque o Pular simula a dungeon inteira com a vida atual. Depois seleciona a dungeon de novo, usa `Pular a dungeon`, lê o resultado e segue para a enfermaria e o salvamento. Se não, joga andar por andar.

### Repetir a dungeon

Para o personagem evoluir, o teste repete a dungeon várias vezes com o mesmo personagem. Cada rodada é: preparar (equipar e curar), jogar e salvar. O número de rodadas fica na variável `${RODADAS_DUNGEON}` (padrão 10) e pode ser trocado na linha de comando:

```bash
robot -d results -v RODADAS_DUNGEON:3 tests/dungeon.robot
```

O loop para antes se o personagem não tiver como se preparar: vida abaixo de 30% e ouro insuficiente para a enfermaria. No fim, mostra um resumo. Exemplo de uma execução com 2 rodadas:

```
===== Rodada 1 de 2 =====
Personagem: nível 1, ouro 999729, vida 100/100
Andar 1: vitória contra LOBO CINZENTO. Jogador 67/100 x Monstro 0/18
Andar 2: vitória contra JAVALI. Jogador 34/100 x Monstro 0/18
Andar 3: derrota para LOBO CINZENTO. Vida do jogador 0/100
Enfermaria: vida 0 -> 100/100 por 201 de ouro
Jogo salvo
===== Rodada 2 de 2 =====
Andar 2: vitória contra JAVALI. Jogador 113/113 (100%)
Personagem subiu de nível
Andar 5: derrota para FERA TRICEFÁLICA. Vida do jogador 0/113
Fim: 2 de 2 rodadas. Concluídas 0, saídas 0, derrotas 2. Personagem nível 2
```

### Salvar o jogo

O keyword `Salvar o jogo` clica no botão **Salvar** da toolbar do canto superior direito e confere o aviso "Jogo salvo!". Assim o nível, os itens e o ouro continuam na próxima execução, e os testes seguem sempre com o mesmo personagem, sem voltar ao nível 1.

Durante o combate a toolbar some, e entre os andares o modal de vitória fica por cima. Por isso o teste salva quando a dungeon termina.

### Loja

Em **Cidade → Mercado → Comprar**, o teste compra Poções Pequenas: escolhe a aba e o item, informa a quantidade, clica em **Comprar** e confere o aviso de sucesso e o desconto exato do ouro.

O teste conta as poções no inventário antes e depois da compra e confere que entraram exatamente as compradas. No fim, salva o jogo.

A loja só libera itens depois que o personagem vence uma dungeon. Enquanto ela estiver vazia, o teste fica como **SKIP** e explica o motivo, em vez de falhar.

### Vender itens repetidos

Em **Cidade → Mercado → Vender**, o teste vende os itens repetidos que não servem mais. Primeiro lê o que está equipado. Depois vende cada item do inventário que é do **mesmo tipo** do equipado e de **raridade igual ou menor**. Por exemplo, com uma Espada Comum equipada, vende as outras Espadas Comuns e guarda o resto.

O tipo e a raridade saem do ícone do item (`weapons/sword-rarity-comum.png`), lido por `resources/libraries/itens.py`. A ordem das raridades é Comum, Incomum, Raro, Místico, Lendário e Ultraje. No fim, o teste confere que o ouro subiu e salva o jogo.

```
10 de 18 itens são repetidos e inferiores ou iguais ao equipado
Espada (comum): vendido
Vendeu 10 itens: ouro 999480 -> 1000080
```

A comparação é só pela raridade: um item melhorado ou encantado da mesma raridade também é vendido.

### PVP

O teste só simula a entrada na sala: abre o PVP, escolhe **Combate Livre**, o modo (1x1 por padrão), entra na fila, confere a tela "Procurando um oponente..." e cancela.

O combate em si não é automatizado. Ele precisaria de uma segunda conta jogando ao mesmo tempo, e como o jogo também salva os dados no navegador, abrir duas contas em abas do mesmo navegador mistura os personagens. O modo **Cooperativo** fica de fora pelo mesmo motivo (e só libera no nível 100).

## Próximos cenários

A automação vai crescer seguindo a jornada de um jogador dentro do jogo.

<!-- Adicione aqui cada novo cenário: o que o teste faz e um print da tela. -->

- [x] Personagem: identificar nível, ouro, vida e equipamentos
- [x] Enfermaria
- [x] Dungeon: combate andar por andar, cura e derrota
- [x] Equipar os itens do inventário antes e durante a dungeon
- [x] Salvar o jogo depois de cada dungeon
- [x] Repetir a dungeon um número definido de vezes
- [x] Concluir uma dungeon inteira
- [x] Escolher a dungeon e conferir o nível mínimo
- [x] Pular a dungeon depois de 3 conclusões
- [x] Loja: comprar poções
- [x] Mercado: vender itens repetidos
- [x] PVP: entrar na fila e cancelar
