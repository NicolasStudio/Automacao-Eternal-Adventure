*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot

*** Keywords ***
Abrir o site e validar o titulo
    Open Browser    ${url}   chrome
    Maximize Browser Window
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

