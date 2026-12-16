*** Settings ***
Resource   ../resources/settings/settings.robot
Resource   ../resources/keywords/basics_keywords.robot
Resource   ../resources/keywords/criar_novo_jogo.robot
Resource   ../resources/keywords/continuar_novo_jogo.robot

Test Setup       Abrir o site e validar o titulo
Test Teardown    Fechar o navegador


*** Test Cases ***
Criar novo jogo
    Validar se estou logado
    Criar novo jogo
    Informar um nome para o personagem
    Validar se a lista de personagens foi carregada e selecionar uma classe
    Selecionar a classe    classe=warrior
    Confirmar a classe selecionada
    Coletar recompensa de atualização se aparecer
    Validar que estou na home do jogo

Não permitir criar personagem com nome já existente
    Validar se estou logado
    Criar novo jogo
    Validar que não é possível usar um nome já existente    ${EXISTING_CHARACTER_NAME}
