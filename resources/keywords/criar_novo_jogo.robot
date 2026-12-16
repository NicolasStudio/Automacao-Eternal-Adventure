*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot
Resource   basics_keywords.robot

*** Keywords ***
Criar novo jogo
    Wait Until Element Is Visible    ${NEW_GAME_BUTTON}    timeout=30s
    Click Element    ${NEW_GAME_BUTTON}

    # Com os 2 espaços de personagem ocupados, o jogo pergunta se pode
    # sobrescrever o personagem atual antes de abrir o modal de nome
    ${pediu_confirmacao}=    Status sem print
    ...    Wait Until Element Is Visible    ${OVERWRITE_YES_BUTTON}    timeout=3s
    IF    ${pediu_confirmacao}
        Click Element    ${OVERWRITE_YES_BUTTON}
    END

    # O modal abre por cima da tela inicial (o botão Novo Jogo continua lá atrás)
    Wait Until Element Is Visible    ${MODAL_NEW_GAME}    timeout=10s

Informar um nome para o personagem
    Wait Until Element Is Visible    ${CHARACTER_NAME_INPUT}    timeout=10s

    # Informar um nome para o personagem (5 a 8 letras/números, único no jogo)
    ${nome}=    Evaluate    "Teste" + str(random.randint(100, 999))    modules=random
    Input Text    ${CHARACTER_NAME_INPUT}    ${nome}

    # O site confere se o nome está livre antes de liberar o botão
    Wait Until Element Is Enabled    ${CONFIRM_BUTTON}    timeout=10s
    Click Element    ${CONFIRM_BUTTON}

Validar se a lista de personagens foi carregada e selecionar uma classe
    Wait Until Element Is Not Visible    ${MODAL_NEW_GAME}    timeout=10s


Selecionar a classe
    [Arguments]    ${classe}
    # Aceita o nome em qualquer caixa: Warrior, WARRIOR ou warrior
    ${classe}=    Evaluate    $classe.lower()
    IF    $classe not in $CLASS_CARDS
        Fail    Classe '${classe}' não existe. Opções: ${CLASS_CARDS.keys()}
    END

    Wait Until Element Is Visible    ${TITLE_SELECT_CLASS}    timeout=10s
    Wait Until Element Is Visible    ${CLASS_CARDS}[${classe}]    timeout=10s
    Click Element    ${CLASS_CARDS}[${classe}]

    # O card clicado ganha a classe "selected" e o botão Começar é liberado
    Wait Until Page Contains Element    ${CLASS_CARDS}[${classe}].selected    timeout=5s
    Element Should Be Enabled    ${START_BUTTON}

    # Pausa para dar tempo de ver a classe escolhida na tela
    Sleep    3s
    
Confirmar a classe selecionada
    Wait Until Element Is Enabled    ${START_BUTTON}    timeout=10s
    Click Element    ${START_BUTTON}
    Wait Until Element Is Not Visible    ${TITLE_SELECT_CLASS}    timeout=10s

Validar que não é possível usar um nome já existente
    [Arguments]    ${nome}
    Wait Until Element Is Visible    ${CHARACTER_NAME_INPUT}    timeout=10s
    Input Text    ${CHARACTER_NAME_INPUT}    ${nome}

    # O site consulta o servidor ("Verificando nome...") e então avisa
    Wait Until Element Contains    ${NAME_ENTRY_ERROR}    Esse nome já está sendo usado.    timeout=10s
    Element Should Be Disabled    ${CONFIRM_BUTTON}