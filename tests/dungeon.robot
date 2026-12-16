*** Settings ***
Resource   ../resources/settings/settings.robot
Resource   ../resources/keywords/basics_keywords.robot
Resource   ../resources/keywords/continuar_novo_jogo.robot
Resource   ../resources/keywords/dungeon.robot

Test Setup       Abrir o site e validar o titulo
Test Teardown    Fechar o navegador


*** Test Cases ***
Repetir a dungeon escolhida
    # Rodadas e dungeon: ${RODADAS_DUNGEON} e ${DUNGEON_ESCOLHIDA} em variables.robot,
    # ou na linha de comando:
    # robot -v RODADAS_DUNGEON:3 -v DUNGEON_ESCOLHIDA:bosque_2 tests/dungeon.robot
    Validar se estou logado
    Continuar o jogo com um personagem existente
    Coletar recompensa de atualização se aparecer
    Validar que estou na home do jogo
    Jogar a dungeon várias vezes    ${RODADAS_DUNGEON}    ${DUNGEON_ESCOLHIDA}
