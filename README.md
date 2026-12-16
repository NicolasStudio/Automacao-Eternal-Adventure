# Automação Eternal Adventure

Testes automatizados de ponta a ponta do [Eternal Adventure](https://nicolasstudio.github.io/Eternal-Adventure/), um RPG de navegador. A automação usa **Robot Framework** com **SeleniumLibrary** e joga como um jogador de verdade: abre o site, faz login, cria ou continua um personagem e confere que o jogo carregou.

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

## Estrutura

```
tests/                        casos de teste (um arquivo por funcionalidade)
resources/
  keywords/                   keywords reutilizáveis, agrupadas por tela
  variables/variables.robot   seletores e dados dos testes
  variables/credenciais.robot e-mail e senha da conta de teste (fora do git)
  settings/settings.robot     bibliotecas usadas
docs/imagens/                 prints usados neste README
```

Os casos de teste só chamam keywords com nomes legíveis, como `Criar novo jogo` e `Selecionar a classe    samurai`. Os seletores, as esperas e os cliques ficam dentro dos keywords.

Cada arquivo de teste abre o navegador no `Test Setup` e fecha no `Test Teardown`. Assim, cada caso começa com um navegador limpo, e o Chrome é fechado mesmo quando o teste falha.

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

## Próximos cenários

A automação vai crescer seguindo a jornada de um jogador dentro do jogo.

<!-- Adicione aqui cada novo cenário: o que o teste faz e um print da tela. -->

- [ ] Dungeons
- [ ] Combate
- [ ] Cidade
- [ ] Personagem e inventário
- [ ] PVP
