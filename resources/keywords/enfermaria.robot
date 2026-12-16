*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot
Resource   basics_keywords.robot
Resource   personagem.robot

*** Keywords ***
Curar vida completa na enfermaria
    # Paga ouro para encher a vida na hora (Recuperação Instantânea).
    # Só funciona fora de combate: a Cidade fica bloqueada na dungeon.
    # Retorna True se a vida ficou cheia e False se faltou ouro.
    Abrir a enfermaria
    ${vida}=    Ler vida do jogador
    IF    ${vida}[atual] >= ${vida}[maxima]
        Log    Vida já está cheia (${vida}[atual]/${vida}[maxima]), nada a curar
        Fechar a enfermaria
        RETURN    ${True}
    END

    ${ouro_antes}=    Ler número do elemento    ${HOSPITAL_GOLD}
    # O jogo só desabilita o botão com a vida cheia (inclusive funciona com 0 de vida)
    ${habilitado}=    Status sem print    Element Should Be Enabled    ${HOSPITAL_INSTANT_HEAL}
    IF    not ${habilitado}
        Fail    Curar Agora está desabilitado (vida ${vida}[atual]/${vida}[maxima])
    END
    Click Element    ${HOSPITAL_INSTANT_HEAL}
    # O jogo responde "Vida restaurada." ou "Ouro insuficiente."
    Wait Until Page Contains Element    ${HOSPITAL_TOAST_RESULT}    timeout=10s
    ${sem_ouro}=    Status sem print    Page Should Contain Element    ${TOAST_OURO_INSUFICIENTE}
    IF    ${sem_ouro}
        Log    Enfermaria: ouro insuficiente para curar (ouro ${ouro_antes}, vida ${vida}[atual]/${vida}[maxima])    WARN
        Fechar a enfermaria
        RETURN    ${False}
    END

    ${vida_depois}=    Ler vida do jogador
    Should Be Equal As Integers    ${vida_depois}[atual]    ${vida_depois}[maxima]
    ...    A enfermaria deveria encher a vida, mas ficou ${vida_depois}[atual]/${vida_depois}[maxima]
    ${ouro_depois}=    Ler número do elemento    ${HOSPITAL_GOLD}
    ${custo}=    Evaluate    ${ouro_antes} - ${ouro_depois}
    Should Be True    ${custo} > 0    O ouro não diminuiu depois da cura (${ouro_antes} -> ${ouro_depois})
    Log    Enfermaria: vida ${vida}[atual] -> ${vida_depois}[atual]/${vida_depois}[maxima] por ${custo} de ouro (${ouro_antes} -> ${ouro_depois})
    Fechar a enfermaria
    RETURN    ${True}

Abrir a enfermaria
    Abrir no menu do jogo    Cidade    ${HOSPITAL_OPTION}
    Wait Until Element Is Visible    ${HOSPITAL_OPTION}    timeout=10s
    Click Element    ${HOSPITAL_OPTION}
    Wait Until Element Is Visible    ${HOSPITAL_MODAL}    timeout=10s

Fechar a enfermaria
    Click Element    ${HOSPITAL_CLOSE}
    Wait Until Element Is Not Visible    ${HOSPITAL_MODAL}    timeout=10s

Ler vida do jogador
    # Barra de HP do painel do jogador: "73 / 120"
    ${texto}=    Get Element Attribute    ${PLAYER_HP_TEXT}    textContent
    ${atual}    ${maxima}=    Evaluate    [int(v) for v in $texto.split("/")]
    ${percentual}=    Evaluate    round($atual * 100 / $maxima)
    &{vida}=    Create Dictionary    atual=${atual}    maxima=${maxima}    percentual=${percentual}
    RETURN    ${vida}
