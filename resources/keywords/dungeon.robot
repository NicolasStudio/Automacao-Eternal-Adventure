*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot
Resource   basics_keywords.robot
Resource   personagem.robot
Resource   enfermaria.robot

*** Keywords ***
Jogar a dungeon
    [Arguments]    ${dungeon}=forest_1
    # Entra na dungeon e joga andar por andar até concluir, sair ou perder.
    # Retorna "concluida", "saiu" (vida baixa sem poção) ou "derrota".
    # Quando sai ou morre, cura a vida na enfermaria antes de terminar.
    Entrar na dungeon    ${dungeon}
    ${andar}=    Set Variable    ${1}
    WHILE    True    limit=50
        ${resultado}=    Aguardar o fim do combate    ${andar}
        IF    $resultado == "derrota"
            Validar que o personagem morreu
            Curar vida completa na enfermaria
            RETURN    derrota
        END

        ${ultimo_andar}=    Fechar modais de nível e aguardar a recompensa
        IF    ${ultimo_andar}
            Concluir a dungeon
            RETURN    concluida
        END

        ${pode_continuar}=    Preparar para o próximo andar
        IF    not ${pode_continuar}
            Click Element    ${REWARD_EXIT}
            Wait Until Element Is Not Visible    ${MONSTER_HP_TEXT}    timeout=15s
            Log    Saiu da dungeon no andar ${andar}: vida abaixo de ${VIDA_MINIMA_PERCENTUAL}% e sem poção    WARN
            Curar vida completa na enfermaria
            RETURN    saiu
        END

        Click Element    ${REWARD_CONTINUE}
        Wait Until Element Is Not Visible    ${REWARD_MODAL}    timeout=10s
        ${andar}=    Evaluate    ${andar} + 1
    END

Entrar na dungeon
    [Arguments]    ${dungeon}
    Wait Until Element Is Visible    ${HUD_NAV_ITEMS}[Dungeons]    timeout=30s
    Click Element    ${HUD_NAV_ITEMS}[Dungeons]
    ${card}=    Set Variable    css:#hud-screen .dungeon-card[data-id="${dungeon}"]
    Wait Until Element Is Visible    ${card}    timeout=10s
    Click Element    ${card}
    Wait Until Element Is Enabled    ${DUNGEON_ENTER_BUTTON}    timeout=10s
    ${texto}=    Get Text    ${DUNGEON_ENTER_BUTTON}
    Log    ${texto}
    Click Element    ${DUNGEON_ENTER_BUTTON}
    # O painel do monstro aparece quando o combate começa
    Wait Until Element Is Visible    ${MONSTER_HP_TEXT}    timeout=30s

Aguardar o fim do combate
    [Arguments]    ${andar}
    # O combate é automático. Termina quando aparece um modal (vitória)
    # ou quando o painel do monstro some (derrota: o jogo sai do combate).
    # Guarda o nome do monstro enquanto o painel dele ainda está na tela
    ${monstro}=    Get Text    ${MONSTER_NAME}
    # Sem print a cada tentativa; o print de falha volta a valer logo depois
    ${terminou}=    Status sem print
    ...    Wait Until Keyword Succeeds    5 min    1 s    Combate terminou
    IF    not ${terminou}    Fail    O combate do andar ${andar} não terminou em 5 minutos
    ${vida_jogador}=    Ler vida    ${PLAYER_HP_TEXT}

    ${venceu}=    Status sem print
    ...    Page Should Contain Element    css:.reward-modal
    IF    not ${venceu}
        Log    Andar ${andar}: derrota para ${monstro}. Vida do jogador ${vida_jogador}[atual]/${vida_jogador}[maxima]    WARN
        RETURN    derrota
    END

    # Vitória: compara as duas barras de vida
    ${vida_monstro}=    Ler vida    ${MONSTER_HP_TEXT}
    Should Be True    ${vida_monstro}[atual] <= 0
    ...    Apareceu o modal de vitória, mas ${monstro} ainda tem ${vida_monstro}[atual] de vida
    Log    Andar ${andar}: vitória contra ${monstro}. Jogador ${vida_jogador}[atual]/${vida_jogador}[maxima] (${vida_jogador}[percentual]%) x Monstro ${vida_monstro}[atual]/${vida_monstro}[maxima]
    RETURN    vitoria

Validar que o personagem morreu
    # Na derrota o jogo sai do combate sozinho e a vida fica zerada
    Wait Until Element Is Not Visible    ${MONSTER_HP_TEXT}    timeout=15s
    Wait Until Element Is Visible    ${HUD_NAVIGATION}    timeout=15s
    ${vida}=    Ler vida    ${PLAYER_HP_TEXT}
    Should Be Equal As Integers    ${vida}[atual]    0
    ...    O personagem perdeu, mas a vida ficou em ${vida}[atual]/${vida}[maxima]
    Log    Personagem morreu: vida ${vida}[atual]/${vida}[maxima]    WARN

Combate terminou
    ${tem_modal}=    Status sem print
    ...    Page Should Contain Element    css:.reward-modal
    IF    ${tem_modal}    RETURN
    # Sem modal: só terminou se o painel do monstro sumiu (derrota)
    Element Should Not Be Visible    ${MONSTER_HP_TEXT}

Ler vida
    [Arguments]    ${locator}
    # "73 / 120" -> {atual: 73, maxima: 120, percentual: 61}
    ${texto}=    Get Element Attribute    ${locator}    textContent
    ${atual}    ${maxima}=    Evaluate    [int(v) for v in $texto.split("/")]
    ${percentual}=    Evaluate    round($atual * 100 / $maxima)
    &{vida}=    Create Dictionary    atual=${atual}    maxima=${maxima}    percentual=${percentual}
    RETURN    ${vida}

Fechar modais de nível e aguardar a recompensa
    # Subir de nível abre um modal antes (andar do meio) ou depois (último
    # andar) da recompensa. Retorna True se for o último andar.
    WHILE    True    limit=20
        ${subiu_nivel}=    Status sem print
        ...    Element Should Be Visible    ${LEVELUP_CLOSE}
        IF    ${subiu_nivel}
            Log    Personagem subiu de nível
            Click Element    ${LEVELUP_CLOSE}
            Sleep    0.5s
            CONTINUE
        END
        ${tem_recompensa}=    Status sem print
        ...    Element Should Be Visible    ${REWARD_MODAL}
        IF    ${tem_recompensa}    BREAK
        Sleep    0.5s
    END
    ${ultimo_andar}=    Status sem print
    ...    Element Should Be Visible    ${REWARD_COLLECT}
    RETURN    ${ultimo_andar}

Concluir a dungeon
    Click Element    ${REWARD_COLLECT}
    # Depois da última recompensa podem vir modais de nível e o de conclusão
    WHILE    True    limit=20
        ${subiu_nivel}=    Status sem print
        ...    Element Should Be Visible    ${LEVELUP_CLOSE}
        IF    ${subiu_nivel}
            Click Element    ${LEVELUP_CLOSE}
            Sleep    0.5s
            CONTINUE
        END
        ${concluiu}=    Status sem print
        ...    Element Should Be Visible    ${DUNGEON_COMPLETE_BUTTON}
        IF    ${concluiu}    BREAK
        Sleep    0.5s
    END
    Click Element    ${DUNGEON_COMPLETE_BUTTON}
    Wait Until Element Is Not Visible    ${MONSTER_HP_TEXT}    timeout=15s
    Log    Dungeon concluída

Preparar para o próximo andar
    # Com vida abaixo do mínimo, abre o inventário pelo modal de recompensa
    # e cura. Retorna False se continuar abaixo do mínimo (sem poção).
    ${vida}=    Ler vida    ${PLAYER_HP_TEXT}
    IF    ${vida}[percentual] >= ${VIDA_MINIMA_PERCENTUAL}    RETURN    ${True}

    Log    Vida em ${vida}[percentual]%, abaixo de ${VIDA_MINIMA_PERCENTUAL}%: abrindo o inventário para curar
    Click Element    ${REWARD_INVENTORY}
    Wait Until Element Is Visible    ${CHARACTER_TAB_STATUS}    timeout=10s
    Curar com poções até a vida mínima
    # Fechar a tela Personagem volta para o modal de recompensa
    Click Element    ${CHARACTER_CLOSE}
    Wait Until Element Is Visible    ${REWARD_CONTINUE}    timeout=10s

    ${vida}=    Ler vida    ${PLAYER_HP_TEXT}
    ${pode_continuar}=    Evaluate    ${vida}[percentual] >= ${VIDA_MINIMA_PERCENTUAL}
    RETURN    ${pode_continuar}

Curar com poções até a vida mínima
    # Precisa estar na tela Personagem. Usa "Curar Vida Completa" quando há
    # mais de uma poção do mesmo tipo, ou "Usar" quando há só uma.
    Click Element    ${CHARACTER_TAB_STATUS}
    Wait Until Element Is Visible    ${INVENTORY_TAB_ITEMS}    timeout=10s
    Click Element    ${INVENTORY_TAB_ITEMS}
    Wait Until Page Contains Element    ${INVENTORY_TAB_ITEMS}.active    timeout=5s
    WHILE    True    limit=10
        ${vida}=    Ler vida    ${PLAYER_HP_TEXT}
        IF    ${vida}[percentual] >= ${VIDA_MINIMA_PERCENTUAL}    BREAK
        ${tem_pocao}=    Status sem print
        ...    Page Should Contain Element    ${INVENTORY_POTION}
        IF    not ${tem_pocao}
            Log    Sem poção no inventário, vida continua em ${vida}[percentual]%    WARN
            BREAK
        END
        Click Element    ${INVENTORY_POTION}
        ${curar_tudo}=    Status sem print
        ...    Element Should Be Visible    ${MAX_HEAL_BUTTON}
        IF    ${curar_tudo}
            Click Element    ${MAX_HEAL_BUTTON}
        ELSE
            Click Element    ${USE_POTION_BUTTON}
        END
        Sleep    0.5s
    END
    ${vida}=    Ler vida    ${PLAYER_HP_TEXT}
    Log    Vida depois da cura: ${vida}[atual]/${vida}[maxima] (${vida}[percentual]%)

Preparar o personagem para a dungeon
    # Antes de entrar: identifica o personagem e, com a vida abaixo do
    # mínimo, enche a vida na enfermaria.
    ${personagem}=    Identificar o personagem
    IF    ${personagem}[vida_percentual] < ${VIDA_MINIMA_PERCENTUAL}
        Log    Vida em ${personagem}[vida_percentual]%: indo para a enfermaria
        Curar vida completa na enfermaria
    END
    ${vida}=    Ler vida    ${PLAYER_HP_TEXT}
    IF    ${vida}[percentual] < ${VIDA_MINIMA_PERCENTUAL}
        Fail    Vida em ${vida}[percentual]% mesmo depois da enfermaria: não dá para entrar na dungeon
    END
