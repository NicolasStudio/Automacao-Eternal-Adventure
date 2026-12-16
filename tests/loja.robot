*** Settings ***
Resource   ../resources/settings/settings.robot
Resource   ../resources/keywords/basics_keywords.robot
Resource   ../resources/keywords/continuar_novo_jogo.robot
Resource   ../resources/keywords/loja.robot

Test Setup       Abrir o site e validar o titulo
Test Teardown    Fechar o navegador


*** Test Cases ***
Comprar poções pequenas na loja
    Validar se estou logado
    Continuar o jogo com um personagem existente
    Coletar recompensa de atualização se aparecer
    Validar que estou na home do jogo
    ${antes}=    Contar poções pequenas no inventário
    Comprar poção pequena    10
    ${depois}=    Contar poções pequenas no inventário
    Should Be Equal As Integers    ${depois}    ${{$antes + 10}}
    Salvar o jogo
