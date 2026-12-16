*** Settings ***
Resource   ../resources/settings/settings.robot
Resource   ../resources/keywords/basics_keywords.robot
Resource   ../resources/keywords/continuar_novo_jogo.robot

Test Setup       Abrir o site e validar o titulo
Test Teardown    Fechar o navegador


*** Test Cases ***
Continuar o jogo ao fazer login
    Validar se estou logado
    Continuar o jogo com um personagem existente
    Coletar recompensa de atualização se aparecer
    Validar que estou na home do jogo
