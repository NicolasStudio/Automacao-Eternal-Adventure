*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot

*** Keywords ***
Continuar o jogo com um personagem existente
    [Arguments]    ${slot}=1
    # Tela inicial > Continuar > "Seus Personagens" > Jogar no slot escolhido
    Wait Until Element Is Enabled    ${CONTINUE_BUTTON}    timeout=30s
    Click Element    ${CONTINUE_BUTTON}
    Wait Until Element Is Visible    ${CHARACTER_SELECT_MODAL}    timeout=10s
    ${jogar}=    Set Variable    ${CHARACTER_SELECT_MODAL} [data-action="play"][data-slot="${slot}"]
    Wait Until Element Is Visible    ${jogar}    timeout=10s
    Click Element    ${jogar}

Validar que estou na home do jogo
    # Se o login caiu direto dentro do jogo, o jogo foi continuado:
    # aparecem a foto e o nome do personagem e o menu de baixo
    Wait Until Element Is Visible    ${HUD_NAVIGATION}    timeout=30s
    Element Should Be Visible    ${HUD_PLAYER_AVATAR}
    Element Should Be Visible    ${HUD_PLAYER_NAME}
    ${nome_personagem}=    Get Text    ${HUD_PLAYER_NAME}
    Log    Jogo continuado com o personagem ${nome_personagem}

    # Confere cada item do menu de baixo
    FOR    ${item}    ${locator}    IN    &{HUD_NAV_ITEMS}
        Element Should Be Visible    ${locator}
        Element Should Contain    ${locator}    ${item}    ignore_case=True
    END
