*** Settings ***
# E-mail e senha da conta de teste ficam fora do git (ver credenciais.example.robot)
Resource    credenciais.robot

*** Variables ***
${URL}                    https://nicolasstudio.github.io/Eternal-Adventure/

${MODAL_LOGIN}            css:.login-panel

${LOADING_SCREEN}         css:#loading-screen .loading-screen

${LOGIN_INPUT}            css:.login-email

${PASSWORD_INPUT}         css:.login-password

${LOGIN_BUTTON}           id:login-submit

# Modal "Conta em uso" (botão Desconectar e continuar)
${SESSION_CONFLICT_CONFIRM}    css:.continue-modal .continue-yes-danger

# Variáveis para criar novo jogo
${NEW_GAME_BUTTON}        css:.btn-new-game

# Continuar: abre "Seus Personagens" (habilitado só se a conta tem personagem)
${CONTINUE_BUTTON}          id:btn-continue
${CHARACTER_SELECT_MODAL}    css:.character-select-modal

${OVERWRITE_YES_BUTTON}      id:home-confirm-yes

${MODAL_NEW_GAME}          css:.continue-modal

${CHARACTER_NAME_INPUT}    css:.continue-modal .name-entry-input

${CONFIRM_BUTTON}          css:.continue-modal .name-entry-confirm

${NAME_ENTRY_ERROR}        css:.continue-modal .name-entry-error

# Nome de personagem que já existe no jogo (caso de nome repetido)
${EXISTING_CHARACTER_NAME}    Teste937

# Tela de seleção de classe
${TITLE_SELECT_CLASS}        css:.class-selection__title

&{CLASS_CARDS}
...    warrior=css:.class-card[data-class="warrior"]
...    archer=css:.class-card[data-class="archer"]
...    mage=css:.class-card[data-class="mage"]
...    barbarian=css:.class-card[data-class="barbarian"]
...    putrid=css:.class-card[data-class="putrid"]
...    mimic=css:.class-card[data-class="mimic"]
...    crazy=css:.class-card[data-class="crazy"]
...    spark=css:.class-card[data-class="spark"]
...    samurai=css:.class-card[data-class="samurai"]
...    singularity=css:.class-card[data-class="singularity"]

${START_BUTTON}              id:btn-start

# Modal "Atualização" com recompensa (botão Coletar)
${UPDATE_REWARD_COLLECT}     css:.update-reward-collect

# Home do jogo (continuar jogo): foto, nome do personagem e menu de baixo
${HUD_PLAYER_AVATAR}         css:#hud-screen .hud-avatar
${HUD_PLAYER_NAME}           css:#hud-screen .hud-name
${HUD_NAVIGATION}            css:#hud-screen .hud-navigation

&{HUD_NAV_ITEMS}
...    Personagem=css:#hud-screen .nav-item[data-view="character"]
...    Dungeons=css:#hud-screen .nav-item[data-view="dungeon"]
...    Cidade=css:#hud-screen .nav-item[data-view="city"]
...    Fazenda=css:#hud-screen .nav-item[data-view="farm"]
...    PVP=css:#hud-screen .nav-item[data-view="pvp"]
...    Cooperativo=css:#hud-screen .nav-item[data-view="coop"]
