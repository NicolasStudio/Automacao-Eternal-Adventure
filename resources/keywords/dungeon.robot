*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot
Resource   basics_keywords.robot
Resource   personagem.robot
Resource   enfermaria.robot

*** Keywords ***
Jogar a dungeon
    [Arguments]    ${dungeon}=forest_1
    # Pula a dungeon se o Skip estiver liberado; senão joga andar por andar.
    # Terminando de qualquer jeito (vitória, saída ou morte), cura na
    # enfermaria se precisar e salva o jogo para não perder o progresso.
    ${pode_pular}=    Verificar se pode pular a dungeon    ${dungeon}
    IF    ${pode_pular}
        # O Pular simula a dungeon inteira com a vida atual: entra com a vida cheia.
        # A enfermaria fica na Cidade, então depois seleciona a dungeon de novo.
        ${curou}=    Curar vida completa na enfermaria
        IF    not ${curou}
            Log    Sem ouro para encher a vida: pulando com a vida atual    WARN
        END
        Selecionar a dungeon    ${dungeon}
        ${resultado}=    Pular a dungeon
        ${vida}=    Ler vida    ${PLAYER_HP_TEXT}
        IF    ${vida}[percentual] < ${VIDA_MINIMA_PERCENTUAL}
            Curar vida completa na enfermaria
        END
    ELSE
        ${resultado}=    Jogar os andares da dungeon    ${dungeon}
    END
    Salvar o jogo
    RETURN    ${resultado}

Jogar os andares da dungeon
    [Arguments]    ${dungeon}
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
            ${vida}=    Ler vida    ${PLAYER_HP_TEXT}
            IF    ${vida}[percentual] < ${VIDA_MINIMA_PERCENTUAL}
                Curar vida completa na enfermaria
            END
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
    Selecionar a dungeon    ${dungeon}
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
    # Pelo "Abrir Inventário" do modal de vitória: equipa o que tiver no
    # inventário e, com vida abaixo do mínimo, usa poções.
    # Retorna False se a vida continuar abaixo do mínimo (sem poção).
    Click Element    ${REWARD_INVENTORY}
    Wait Until Element Is Visible    ${CHARACTER_TAB_STATUS}    timeout=10s
    Equipar itens do inventário
    ${vida}=    Ler vida    ${PLAYER_HP_TEXT}
    IF    ${vida}[percentual] < ${VIDA_MINIMA_PERCENTUAL}
        Log    Vida em ${vida}[percentual]%, abaixo de ${VIDA_MINIMA_PERCENTUAL}%: usando poções
        Curar com poções até a vida mínima
    END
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
    # Falha se o personagem não puder entrar (vida baixa e sem ouro para curar)
    ${pronto}=    Tentar preparar o personagem para a dungeon
    IF    not ${pronto}
        Fail    Personagem não está pronto para a dungeon: vida abaixo de ${VIDA_MINIMA_PERCENTUAL}% e sem ouro para a enfermaria
    END

Tentar preparar o personagem para a dungeon
    # Identifica o personagem, equipa o que tiver no inventário e, com a vida
    # abaixo do mínimo, cura na enfermaria. Retorna True se pode entrar.
    ${personagem}=    Identificar o personagem
    Log    Personagem: nível ${personagem}[nivel], ouro ${personagem}[ouro], vida ${personagem}[vida_atual]/${personagem}[vida_maxima]
    Equipar itens do inventário
    IF    ${personagem}[vida_percentual] < ${VIDA_MINIMA_PERCENTUAL}
        Log    Vida em ${personagem}[vida_percentual]%: indo para a enfermaria
        Curar vida completa na enfermaria
    END
    ${vida}=    Ler vida    ${PLAYER_HP_TEXT}
    ${pronto}=    Evaluate    ${vida}[percentual] >= ${VIDA_MINIMA_PERCENTUAL}
    RETURN    ${pronto}

Jogar a dungeon várias vezes
    [Arguments]    ${rodadas}=${RODADAS_DUNGEON}    ${dungeon}=${DUNGEON_ESCOLHIDA}
    # Repete preparar + jogar a dungeon até ${rodadas} vezes. Para antes se o
    # personagem não puder entrar (vida baixa e sem ouro para a enfermaria).
    # Retorna quantas vezes deu cada resultado.
    # Sem nível para a dungeon escolhida, o teste para aqui (SKIP) com o motivo
    ${sem_nivel}=    Validar nível para a dungeon    ${dungeon}
    IF    $sem_nivel
        Skip    ${sem_nivel}
    END
    &{resumo}=    Create Dictionary    concluida=${0}    saiu=${0}    derrota=${0}
    ${jogadas}=    Set Variable    ${0}
    FOR    ${rodada}    IN RANGE    1    ${rodadas} + 1
        Log    ===== Rodada ${rodada} de ${rodadas} =====
        ${pronto}=    Tentar preparar o personagem para a dungeon
        IF    not ${pronto}
            Log    Parando na rodada ${rodada}: vida abaixo de ${VIDA_MINIMA_PERCENTUAL}% e sem ouro para a enfermaria    WARN
            BREAK
        END
        ${resultado}=    Jogar a dungeon    ${dungeon}
        Log    Rodada ${rodada}: ${resultado}
        ${resumo}[${resultado}]=    Evaluate    ${resumo}[${resultado}] + 1
        ${jogadas}=    Evaluate    ${jogadas} + 1
    END
    ${personagem}=    Identificar o personagem
    Log    Fim: ${jogadas} de ${rodadas} rodadas. Concluídas ${resumo}[concluida], saídas ${resumo}[saiu], derrotas ${resumo}[derrota]. Personagem nível ${personagem}[nivel], ouro ${personagem}[ouro]
    Salvar o jogo
    RETURN    ${resumo}
