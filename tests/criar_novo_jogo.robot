*** Settings ***
Resource   ../resources/settings/settings.robot
Resource   ../resources/keywords/basics_keywords.robot
Resource   ../resources/keywords/criar_novo_jogo.robot
Resource   ../resources/keywords/continuar_novo_jogo.robot


*** Test Cases ***
Criar novo jogo
    Abrir o site e validar o titulo
    Validar se estou logado
    Criar novo jogo
    Informar um nome para o personagem
    Validar se a lista de personagens foi carregada e selecionar uma classe
    Selecionar a classe    classe=warrior
    Confirmar a classe selecionada
    Coletar recompensa de atualização se aparecer
    Validar que estou na home do jogo
    [Teardown]    Fechar o navegador

Não permitir criar personagem com nome já existente
    Abrir o site e validar o titulo
    Validar se estou logado
    Criar novo jogo
    Validar que não é possível usar um nome já existente    ${EXISTING_CHARACTER_NAME}
    [Teardown]    Fechar o navegador

