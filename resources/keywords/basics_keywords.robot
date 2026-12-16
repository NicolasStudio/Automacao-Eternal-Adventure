*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot

*** Keywords ***
Abrir o site e validar o titulo
    # Chrome sem som: a música do jogo não toca durante os testes
    # ${BROWSER}: chrome (com janela) ou headlesschrome (sem janela, usado no GitHub Actions)
    Open Browser    ${url}   ${BROWSER}
    ...    options=add_argument("--mute-audio");add_argument("--window-size=1920,1080")
    # Sem janela, maximizar encolhe a tela: fica o tamanho de --window-size
    IF    "headless" not in $BROWSER    Maximize Browser Window
    Title Should Be    Eternal Adventure

Validar se estou logado
    Wait Until Page Does Not Contain Element    ${LOADING_SCREEN}    timeout=60s
    ${modal_visivel}=    Status sem print
    ...    Wait Until Element Is Visible    ${MODAL_LOGIN}    timeout=30s
    IF    ${modal_visivel}
        Log    Modal de login visível
        Efetuar login com usuário e senha válidos
    ELSE
        Log    Modal de login não apareceu, usuário já está logado
        Desconectar sessão anterior se a conta estiver em uso
    END

Efetuar login com usuário e senha válidos
    Wait Until Element Is Visible    ${LOGIN_INPUT}    timeout=10s
    Input Text    ${LOGIN_INPUT}    ${EMAIL}
    Input Text    ${PASSWORD_INPUT}    ${PASSWORD}
    Click Element    ${LOGIN_BUTTON}
    Desconectar sessão anterior se a conta estiver em uso
    Wait Until Element Is Not Visible    ${MODAL_LOGIN}    timeout=30s

Desconectar sessão anterior se a conta estiver em uso
    # Se a conta ficou aberta em outro navegador (ex: execução anterior que
    # não fechou o Chrome), o jogo mostra o modal "Conta em uso"
    ${conta_em_uso}=    Status sem print
    ...    Wait Until Element Is Visible    ${SESSION_CONFLICT_CONFIRM}    timeout=5s
    IF    ${conta_em_uso}
        Log    Conta em uso em outro lugar, desconectando a sessão anterior
        Click Element    ${SESSION_CONFLICT_CONFIRM}
        Wait Until Element Is Not Visible    ${SESSION_CONFLICT_CONFIRM}    timeout=10s
    END

Coletar recompensa de atualização se aparecer
    # Ao entrar no jogo, cada personagem recebe uma vez o modal "Atualização"
    # (ouro + itens da colheita). Ele só fecha clicando em Coletar.
    ${tem_recompensa}=    Status sem print
    ...    Wait Until Element Is Visible    ${UPDATE_REWARD_COLLECT}    timeout=5s
    IF    ${tem_recompensa}
        Log    Modal de recompensa visível, coletando
        Click Element    ${UPDATE_REWARD_COLLECT}
        Wait Until Element Is Not Visible    ${UPDATE_REWARD_COLLECT}    timeout=10s
    END

Fechar o navegador
    # Fecha todas as janelas abertas pelo teste, mesmo se ele falhou no meio
    Close All Browsers

Status sem print
    [Arguments]    ${keyword}    @{argumentos}    &{nomeados}
    # Igual ao Run Keyword And Return Status, mas sem o print de falha do
    # Selenium: verificações do tipo "se aparecer" não enchem a pasta results
    ${anterior}=    Register Keyword To Run On Failure    NONE
    ${status}=    Run Keyword And Return Status    ${keyword}    @{argumentos}    &{nomeados}
    Register Keyword To Run On Failure    ${anterior}
    RETURN    ${status}

Abrir no menu do jogo
    [Arguments]    ${item}    ${elemento_da_tela}
    # Clicar num item do menu de baixo que já está aberto fecha a tela.
    # Só clica se a tela ainda não estiver aberta.
    Wait Until Element Is Visible    ${HUD_NAV_ITEMS}[${item}]    timeout=30s
    ${ja_aberta}=    Status sem print    Element Should Be Visible    ${elemento_da_tela}
    IF    not ${ja_aberta}
        Click Element    ${HUD_NAV_ITEMS}[${item}]
    END

Salvar o jogo
    # Botão Salvar da hud-toolbar: grava o progresso (nível, itens, ouro)
    # para a próxima execução continuar de onde parou.
    # A toolbar só existe fora de combate.
    Fechar telas abertas do jogo
    Wait Until Element Is Visible    ${HUD_TOOLBAR_TOGGLE}    timeout=15s
    # A toolbar pode estar recolhida: abre pela seta antes de achar o Salvar
    ${aberta}=    Status sem print    Element Should Be Visible    ${HUD_SAVE_BUTTON}
    IF    not ${aberta}
        Click Element    ${HUD_TOOLBAR_TOGGLE}
        Wait Until Element Is Visible    ${HUD_SAVE_BUTTON}    timeout=5s
    END
    Click Element    ${HUD_SAVE_BUTTON}
    Wait Until Element Contains    ${GAME_TOAST}    Jogo salvo!    timeout=10s
    Log    Jogo salvo

Fechar telas abertas do jogo
    # Cidade, Personagem e Dungeons abrem por cima da toolbar
    ${aberta}=    Status sem print    Element Should Be Visible    ${HUD_OPEN_WINDOW_CLOSE}
    IF    ${aberta}
        Click Element    ${HUD_OPEN_WINDOW_CLOSE}
        Wait Until Element Is Not Visible    ${HUD_OPEN_WINDOW_CLOSE}    timeout=10s
    END

Selecionar a dungeon
    [Arguments]    ${dungeon}=forest_1
    # ${dungeon}: chave de &{DUNGEONS} (ex: bosque_1) ou id do jogo (forest_1).
    # Abre Dungeons, vai até a página do card, clica nele e devolve quantas
    # vezes ela já foi concluída (o selo do card mostra "N/3").
    ${card}=    Card da dungeon    ${dungeon}
    Abrir no menu do jogo    Dungeons    ${DUNGEON_PREV_PAGE}
    Wait Until Element Is Visible    ${DUNGEON_PREV_PAGE}    timeout=10s
    Ir até a página da dungeon    ${card}
    Click Element    ${card}
    Wait Until Page Contains Element    ${card}.selected    timeout=5s
    ${selo}=    Get Text    ${card} .dungeon-clears-badge
    ${concluida}=    Evaluate    int($selo.split("/")[0])
    RETURN    ${concluida}

Card da dungeon
    [Arguments]    ${dungeon}
    ${id}=    Evaluate    $DUNGEONS.get($dungeon, $dungeon)
    RETURN    css:#hud-screen .dungeon-card[data-id="${id}"]

Ir até a página da dungeon
    [Arguments]    ${card}
    # As dungeons ficam em várias páginas e só a página atual existe na tela
    ${achou}=    Status sem print    Page Should Contain Element    ${card}
    IF    ${achou}    RETURN
    # Volta para a primeira página e avança até encontrar o card
    WHILE    True    limit=30
        ${tem_anterior}=    Status sem print    Element Should Be Enabled    ${DUNGEON_PREV_PAGE}
        IF    not ${tem_anterior}    BREAK
        Click Element    ${DUNGEON_PREV_PAGE}
    END
    WHILE    True    limit=30
        ${achou}=    Status sem print    Page Should Contain Element    ${card}
        IF    ${achou}    RETURN
        ${tem_proxima}=    Status sem print    Element Should Be Enabled    ${DUNGEON_NEXT_PAGE}
        IF    not ${tem_proxima}    BREAK
        Click Element    ${DUNGEON_NEXT_PAGE}
    END
    Fail    Dungeon não encontrada em nenhuma página: ${card}

Validar nível para a dungeon
    [Arguments]    ${dungeon}=forest_1
    # Compara o nível do personagem com o nível mínimo do card.
    # Retorna ${EMPTY} se pode entrar, ou a mensagem de nível insuficiente.
    Selecionar a dungeon    ${dungeon}
    ${card}=    Card da dungeon    ${dungeon}
    ${nivel_minimo}=    Get Element Attribute    ${card}    data-level
    ${nome}=    Get Element Attribute    ${card}    data-name
    ${texto_nivel}=    Get Text    ${HUD_PLAYER_LEVEL}
    ${nivel}=    Evaluate    int(re.sub(r"\\D", "", $texto_nivel))    modules=re
    ${pode}=    Evaluate    ${nivel} >= ${nivel_minimo}
    IF    ${pode}
        Log    ${nome} (${dungeon}): exige nível ${nivel_minimo}, personagem nível ${nivel}
        ${motivo}=    Set Variable    ${EMPTY}
    ELSE
        ${motivo}=    Set Variable    Você não tem nível suficiente: a dungeon ${dungeon} (${nome}) exige nível ${nivel_minimo}, personagem está no nível ${nivel}
        Log    ${motivo}    WARN
    END
    RETURN    ${motivo}

Verificar se pode pular a dungeon
    [Arguments]    ${dungeon}=forest_1
    # Depois de concluir a mesma dungeon 3 vezes, o jogo libera o botão Skip.
    # Retorna True se o Skip está disponível.
    ${concluida}=    Selecionar a dungeon    ${dungeon}
    ${pode_pular}=    Status sem print    Element Should Be Enabled    ${DUNGEON_SKIP_BUTTON}
    IF    ${pode_pular}
        ${pode_pular}=    Status sem print    Element Should Be Visible    ${DUNGEON_SKIP_BUTTON}
    END
    ${texto}=    Set Variable If    ${pode_pular}    pode pular    precisa jogar
    Log    Dungeon ${dungeon}: concluída ${concluida}/3 vezes, ${texto}
    # Confere a regra: Skip só com 3 conclusões (o nível mínimo também conta)
    IF    ${pode_pular} and ${concluida} < 3
        Log    Skip apareceu com só ${concluida}/3 conclusões    WARN
    ELSE IF    not ${pode_pular} and ${concluida} >= 3
        Log    Dungeon concluída 3 vezes, mas o Skip não apareceu (nível abaixo do mínimo?)    WARN
    END
    RETURN    ${pode_pular}

Pular a dungeon
    # Precisa estar com a dungeon selecionada e o Skip liberado. O jogo simula
    # a dungeon inteira e mostra o resultado. Retorna "concluida" ou "derrota".
    Click Element    ${DUNGEON_SKIP_BUTTON}
    Wait Until Element Is Visible    ${DUNGEON_SKIP_CONFIRM}    timeout=10s
    Click Element    ${DUNGEON_SKIP_CONFIRM}
    Wait Until Element Is Visible    ${DUNGEON_SKIP_RESULT_TITLE}    timeout=30s
    ${titulo}=    Get Text    ${DUNGEON_SKIP_RESULT_TITLE}
    ${valores}=    Get WebElements    ${DUNGEON_SKIP_RESULT_VALUES}
    @{textos}=    Evaluate    [v.text for v in $valores]
    Log    Skip: ${titulo} ${textos}
    ${resultado}=    Set Variable If    "derrotado" in $titulo.lower()    derrota    concluida
    Click Element    ${DUNGEON_SKIP_RESULT_CONTINUE}
    Wait Until Element Is Not Visible    ${DUNGEON_SKIP_RESULT_CONTINUE}    timeout=10s
    RETURN    ${resultado}

