*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot
Resource   basics_keywords.robot

*** Keywords ***
Entrar na fila do PVP e cancelar
    [Arguments]    ${modo}=1v1
    # Só simula a entrada na sala: o combate em si não é automatizado
    # (precisaria de uma segunda conta jogando ao mesmo tempo, e o save
    # local mistura os personagens entre abas do navegador).
    # ${modo}: 1v1, 2v2 ou 3v3
    Abrir no menu do jogo    PVP    ${PVP_LOBBY_ENTER}
    Wait Until Element Is Visible    ${PVP_LOBBY_ENTER}    timeout=10s
    Click Element    ${PVP_LOBBY_ENTER}

    # Combate Livre (o Ranqueado ainda está "em breve")
    Wait Until Element Is Visible    ${PVP_CHOICE_FREE}    timeout=10s
    Click Element    ${PVP_CHOICE_FREE}

    ${botao_modo}=    Set Variable    css:#hud-screen .pvp-mode-btn[data-mode="${modo}"]
    Wait Until Element Is Visible    ${botao_modo}    timeout=10s
    Click Element    ${botao_modo}

    Wait Until Element Is Visible    ${PVP_JOIN}    timeout=10s
    Click Element    ${PVP_JOIN}
    Wait Until Element Is Visible    ${PVP_SEARCHING}    timeout=10s
    ${status}=    Get Text    ${PVP_SEARCHING}
    Log    Na fila do PVP ${modo}: ${status}

    # Sai da fila logo em seguida, antes de achar um oponente de verdade
    Click Element    ${PVP_CANCEL}
    Wait Until Element Is Visible    ${PVP_JOIN}    timeout=10s
    Log    Saiu da fila do PVP ${modo}
    Click Element    ${PVP_CLOSE}
